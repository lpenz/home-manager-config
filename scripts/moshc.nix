{ pkgs }:
''
  #!/bin/bash

  dest=$1
  shift

  set -e -x

  if [ -z "$dest" ] || [[ $dest == -* ]]; then
      echo "moshc: missing destination" >&2
      exit 2
  fi

  runtime=''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
  agent_socket="$runtime/ssh-agent.sock"
  gnupghome="$runtime/gnupg-forwarded"
  ssh_unit=$(systemd-escape --template=ssh-agent@.service -- "$dest")
  gpg_unit=$(systemd-escape --template=gpg-agent@.service -- "$dest")

  cleanup() {
      systemctl --user stop "$ssh_unit" "$gpg_unit"
  }
  trap cleanup EXIT
  trap 'exit 0' HUP INT TERM

  systemctl --user start "$ssh_unit"
  systemctl --user start "$gpg_unit"

  # Nix's mosh hardcodes Nix openssh (Nix glibc, no mDNS NSS) and its perl
  # cannot canonicalize .local names, so use Debian's ssh and remote IP mode.
  # No ControlPath: moshc does not use the ssh-master control socket.
  # --server prefixes SSH_AUTH_SOCK and GNUPGHOME so mosh-server and its shell
  # can reach the reverse-forwarded SSH and GPG agent sockets.
  ${pkgs.mosh}/bin/mosh \
      --client=${pkgs.mosh}/bin/mosh-client \
      --server="SSH_AUTH_SOCK=$agent_socket GNUPGHOME=$gnupghome mosh-server" \
      --experimental-remote-ip=remote \
      --ssh=/usr/bin/ssh \
      "$dest" \
      "$@"
''
