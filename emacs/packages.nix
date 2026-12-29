# Emacs packages and tree-sitter grammars managed by home-manager.
# Used by `programs.emacs.extraPackages` in ../emacs.nix.
{ pkgs, epkgs }:

let
  gitPackage =
    { pname
    , version
    , owner
    , repo
    , rev
    , sha256
    , packageRequires ? [ ]
    }:
    epkgs.trivialBuild {
      inherit pname version packageRequires;
      src = pkgs.fetchFromGitHub {
        inherit owner repo rev sha256;
      };
    };

  grammars = epkgs.treesit-grammars.with-grammars (p: with p; [
    tree-sitter-bash
    tree-sitter-json
    tree-sitter-nix
    tree-sitter-python
    tree-sitter-rust
    tree-sitter-toml
    tree-sitter-yaml
  ]);

in
(with epkgs; [
  apheleia
  cape
  clang-format
  cmake-mode
  consult
  consult-flycheck
  corfu
  direnv
  dockerfile-mode
  dts-mode
  embark
  embark-consult
  esh-autosuggest
  evil
  evil-collection
  evil-nerd-commenter
  fill-column-indicator
  fish-mode
  flycheck
  flycheck-eglot
  flycheck-plantuml
  general
  git-gutter
  go-mode
  graphviz-dot-mode
  haskell-mode
  jinja2-mode
  lsp-mode
  lsp-pyright
  lua-mode
  magit
  marginalia
  markdown-mode
  mood-line
  ninja-mode
  nix-ts-mode
  orderless
  plantuml-mode
  rpm-spec-mode
  spacemacs-theme
  vertico
  which-key
  yaml
  yang-mode
  yasnippet
]) ++ [
  grammars

  (gitPackage {
    pname = "counshell";
    version = "0.1";
    owner = "lpenz";
    repo = "counshell";
    rev = "3b992810dbcc46983b039d9519bf340f23744d05";
    sha256 = "sha256-5+ZQp8Y075oMdfq948SQ15YvH2CeX80sCF9A0VEkNnY=";
    packageRequires = with epkgs; [ swiper counsel projectile ];
  })

  (gitPackage {
    pname = "aweshell";
    version = "4.5";
    owner = "manateelazycat";
    repo = "aweshell";
    rev = "db495f29eef9013cf6b3796c3797e0ec76352e3f";
    sha256 = "sha256-GbVYrudEvGqS6nrns1LS1BsC09soFqMP5oQuZVXIE2E=";
  })

  (gitPackage {
    pname = "flycheck-omnilint";
    version = "0.1";
    owner = "lpenz";
    repo = "flycheck-omnilint";
    rev = "81f8e8d68d9d6b5537994c6a348eaa16825c8be8";
    sha256 = "sha256-FFw2zTdBLc8zActGDwon4m+ORpQBCfdZr/9uEkblRL4=";
    packageRequires = [ epkgs.flycheck ];
  })
]
