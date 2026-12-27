{ pkgs, ... }:

let
  sshAgentClean = pkgs.writeScript "ssh-agent-clean" (import ./ssh-agent-clean.nix { inherit pkgs; });
  sshAgentStart = pkgs.writeScript "ssh-agent-start" (import ./ssh-agent-start.nix { inherit pkgs; });
  sshAgentReady = pkgs.writeScript "ssh-agent-ready" (import ./ssh-agent-ready.nix { inherit pkgs; });
in
{
  # Reverse-forward the local SSH agent socket to %I so mosh sessions can use it.
  xdg.configFile."systemd/user/ssh-agent@.service".text = ''
    [Unit]
    Description=Reverse-forward SSH agent to %I
    After=network-online.target
    Wants=network-online.target

    [Service]
    Type=simple
    ExecStartPre=${sshAgentClean} %I %t
    ExecStart=${sshAgentStart} %I %t
    ExecStartPost=${sshAgentReady} %I %t
    Restart=on-failure
    RestartSec=5
    TimeoutStartSec=15s
  '';
}
