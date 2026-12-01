{
  description = "lpenz's home-manager config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cachix.url = "github:cachix/cachix";
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    omnilint = {
      url = "github:lpenz/omnilint/0.10.3";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, cachix, nixvim, omnilint, ... }:
    let
      user = "lpenz";
      urxvtnotify = ./scripts/urxvt-notify;
      mkHomeConfig = system: extraModules:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          pkgsUnstable = import nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
          };
          execpermfix = (import ./mypkgs/execpermfix.nix) { inherit pkgs; };
          fundle = (import ./mypkgs/fundle.nix) { inherit pkgs; };
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit user urxvtnotify execpermfix omnilint fundle pkgsUnstable;
          };
          modules = [
            nixvim.homeModules.nixvim
            ./home.nix
          ] ++ extraModules;
        };
    in
    {
      homeConfigurations = {
        "lpenz@htpc" = mkHomeConfig "aarch64-linux" [ ];
        "lpenz" = mkHomeConfig "x86_64-linux" [ ];
        "lpenz@carbonl" = mkHomeConfig "x86_64-linux" [ ./carbonl.nix ];
      };
    };
}
