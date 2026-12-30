{ pkgs, ... }:

let
  sshMasterStart = pkgs.writeScript "ssh-master-start" (import ./ssh-master-start.nix { inherit pkgs; });
  sshMasterReady = pkgs.writeScript "ssh-master-ready" (import ./ssh-master-ready.nix { inherit pkgs; });
in
{
  # SSH ControlMaster template unit that also reverse-forwards the local SSH
  # and GPG agent sockets so mosh sessions can use them. Start an instance with:
  #   systemctl --user start ssh-master@HOST
  # sshc and moshc start instances on demand and never stop them on exit;
  # stop the unit to disconnect and tear down the forwards.
  # ExecStartPost waits for the control socket and forwarded agent sockets so
  # the start job only completes once everything is ready.
  xdg.configFile."systemd/user/ssh-master@.service".text = ''
    [Unit]
    Description=SSH ControlMaster and agent forwards to %I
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
