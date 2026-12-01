{
  description = "lpenz's home-manager config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    systems.url = "github:nix-systems/default";
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
    };
    omnilint = {
      url = "github:lpenz/omnilint/0.11.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs-unstable";
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, nixvim, omnilint, llm-agents, ... }:
    let
      user = "lpenz";
      urxvtnotify = ./scripts/urxvt-notify;
      mkHomeConfig = system: extraModules: extraSpecialArgs:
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
          } // extraSpecialArgs;
          modules = [
            nixvim.homeModules.nixvim
            ./home.nix
          ] ++ extraModules;
        };
    in
    {
      homeConfigurations = {
        "lpenz@htpc" = mkHomeConfig "aarch64-linux" [ ] { };
        "lpenz" = mkHomeConfig "x86_64-linux" [ ] { };
        "lpenz@carbonl" = mkHomeConfig "x86_64-linux" [ ./carbonl.nix ] {
          inherit llm-agents;
        };
      };
    };
}
