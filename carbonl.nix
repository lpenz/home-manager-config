{ pkgs, pkgsUnstable, llm-agents, ... }:

let
  llmAgentPkgs = llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.file."bin/freebuff".source = "${llmAgentPkgs.freebuff}/bin/freebuff";

  programs.opencode = {
    enable = true;
    package = pkgsUnstable.opencode;
  };
}
