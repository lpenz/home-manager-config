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
  control_path="$runtime/ssh-control-%C"
  master_unit=$(systemd-escape --template=ssh-master@.service -- "$dest")

  # Start and reuse the shared master (which also carries the agent forwards);
  # never stop it on exit (like sshc).
  systemctl --user start "$master_unit"

  # Use the remote user's runtime dir, which may differ from the local one.
  remote_runtime=$(/usr/bin/ssh -o BatchMode=yes -o ControlMaster=auto -o "ControlPath=$control_path" -o ControlPersist=no -o ForwardAgent=no -o ForwardX11=no "$dest" /bin/sh -s <<'REMOTE'
  printf %s "''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
  REMOTE
  )
  agent_socket="$remote_runtime/ssh-agent.sock"
  gnupghome="$remote_runtime/gnupg-forwarded"
  gpg_socket="$remote_runtime/gpg-agent.sock"
  env_prefix="XDG_RUNTIME_DIR=$remote_runtime SSH_AUTH_SOCK=$agent_socket GNUPGHOME=$gnupghome GPG_AGENT_SOCKET=$gpg_socket"

  # Nix's mosh hardcodes Nix openssh (Nix glibc, no mDNS NSS) and its perl
  # cannot canonicalize .local names, so use Debian's ssh and remote IP mode.
  # --server prefixes XDG_RUNTIME_DIR, SSH_AUTH_SOCK, GNUPGHOME and
  # GPG_AGENT_SOCKET so mosh-server and its shell resolve the same remote
  # runtime dir and socket paths as ssh-master-start.

  # Some session launchers drop the environment set only on mosh-server, so
  # repeat the agent variables on the session command as well.
  if [ "''${1:-}" = "--" ]; then
      shift
      # mosh-server execs the session command directly, so run it through env.
      set -- -- env \
          "XDG_RUNTIME_DIR=$remote_runtime" \
          "SSH_AUTH_SOCK=$agent_socket" \
          "GNUPGHOME=$gnupghome" \
          "GPG_AGENT_SOCKET=$gpg_socket" \
          "$@"
  fi

  ${pkgs.mosh}/bin/mosh \
      --client=${pkgs.mosh}/bin/mosh-client \
      --server="$env_prefix mosh-server" \
      --experimental-remote-ip=remote \
      --ssh="/usr/bin/ssh -o ControlMaster=auto -o ControlPath=$control_path -o ControlPersist=no -o ForwardAgent=no -o ForwardX11=no" \
      "$dest" \
      "$@"
''
