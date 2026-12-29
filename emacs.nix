{ config, lib, pkgs, ... }:

let
  # Only link real .el source files; skip hidden or generated files such as
  # .user-lisp-autoloads.el.  user-lisp itself stays a writable directory so
  # Emacs can write .elc files, autoloads, and load autoload definitions.
  userLispFiles = lib.filterAttrs
    (name: type:
      type == "regular"
      && lib.hasSuffix ".el" name
      && !lib.hasPrefix "." name)
    (builtins.readDir ./emacs/user-lisp);

  userLispLinks = lib.mapAttrs'
    (name: _:
      lib.nameValuePair ".emacs.d/user-lisp/${name}" {
        source = ./emacs/user-lisp + "/${name}";
      })
    userLispFiles;
in
{
  programs.emacs = {
    enable = true;
    package = pkgs.emacs;
    extraPackages = epkgs:
      import ./emacs/packages.nix { inherit pkgs epkgs; } ++ [ epkgs.relint ];
  };

  home = {
    file = userLispLinks // {
      ".emacs.d/init.el".source = ./emacs/init.el;
      ".emacs.d/early-init.el".source = ./emacs/early-init.el;
      "bin/emacs".source = "${config.programs.emacs.finalPackage}/bin/emacs";
      "bin/emacsclient".source = "${config.programs.emacs.finalPackage}/bin/emacsclient";
    };

    packages = with pkgs; [
      plantuml
      graphviz
      global
      rust-analyzer
      nerd-fonts.meslo-lg
      noto-fonts-color-emoji
    ];

    # Store files all have mtime 1970-01-01, so stale .elc files in the writable
    # user-lisp directory would otherwise appear newer than updated symlinks.
    activation.cleanEmacsUserLisp = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      emacsDir="${config.home.homeDirectory}/.emacs.d"

      if [ -d "$emacsDir/user-lisp" ]; then
        $DRY_RUN_CMD ${pkgs.findutils}/bin/find "$emacsDir/user-lisp" -maxdepth 1 -name '*.elc' -delete
        $DRY_RUN_CMD ${pkgs.coreutils}/bin/rm -f "$emacsDir/user-lisp/.user-lisp-autoloads.el"
      fi

      # Seed writable snippets without clobbering local edits.
      $DRY_RUN_CMD ${pkgs.coreutils}/bin/mkdir -p "$emacsDir/snippets"
      $DRY_RUN_CMD ${pkgs.coreutils}/bin/cp -rn "${./emacs/snippets}/." "$emacsDir/snippets/"
    '';
  };
}
