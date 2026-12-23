{ pkgs, ... }:

let
  sshMasterStart = pkgs.writeScript "ssh-master-start" (import ./ssh-master-start.nix { inherit pkgs; });
  sshMasterReady = pkgs.writeScript "ssh-master-ready" (import ./ssh-master-ready.nix { inherit pkgs; });
in
{
  # SSH ControlMaster template unit. Start an instance with:
  #   systemctl --user start ssh-master@HOST
  # "sshc HOST" reuses the connection; stopping the instance terminates it.
  # ExecStartPost waits for the control socket so the start job only completes
  # once the master is accepting multiplexed clients.
  xdg.configFile."systemd/user/ssh-master@.service".text = ''
    [Unit]
    Description=SSH ControlMaster connection to %I
    After=network-online.target
    Wants=network-online.target

    [Service]
    Type=simple
    Environment=DISPLAY=:0
    Environment=XAUTHORITY=%h/.Xauthority
    ExecStart=${sshMasterStart} %I %t
    ExecStartPost=${sshMasterReady} %I %t
    TimeoutStartSec=15s
  '';
}
