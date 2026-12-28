{ pkgs, ... }:

let
  gpgAgentClean = pkgs.writeScript "gpg-agent-clean" (import ./gpg-agent-clean.nix { inherit pkgs; });
  gpgAgentStart = pkgs.writeScript "gpg-agent-start" (import ./gpg-agent-start.nix { inherit pkgs; });
  gpgAgentReady = pkgs.writeScript "gpg-agent-ready" (import ./gpg-agent-ready.nix { inherit pkgs; });
in
{
  # Reverse-forward the local gpg-agent.extra socket to %I so mosh sessions
  # can use the local GPG agent without disturbing the remote one.
  xdg.configFile."systemd/user/gpg-agent@.service".text = ''
    [Unit]
    Description=Reverse-forward GPG agent to %I
    After=network-online.target
    Wants=network-online.target

    [Service]
    Type=simple
    ExecStartPre=${gpgAgentClean} %I %t
    ExecStart=${gpgAgentStart} %I %t
    ExecStartPost=${gpgAgentReady} %I %t
    Restart=on-failure
    RestartSec=5
    TimeoutStartSec=15s
  '';
}
