{ pkgs }:
''
  #!${pkgs.bash}/bin/bash

  set -e -x

  dest=$1
  local_runtime=$2

  # Clean stale sockets and prepare GNUPGHOME on the remote over one direct
  # connection (remote sshd has StreamLocalBindUnlink=no), and print the remote
  # runtime dir and gpg agent socket path on the last two lines.
  # The GPG socket lives beside ssh-agent.sock in the remote runtime dir;
  # gpg finds it through a symlink at the path remote gpgconf expects.
  out=$(/usr/bin/ssh \
      -o BatchMode=yes \
      -o ControlMaster=no \
      -o ControlPath=none \
      -o ForwardAgent=no \
      -o ForwardX11=no \
      "$dest" /bin/sh -s <<'REMOTE'
  set -e -x
  runtime=''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
  gnupghome="$runtime/gnupg-forwarded"
  gpg_sock="$runtime/gpg-agent.sock"
  expected_sock=$(/usr/bin/gpgconf --homedir "$gnupghome" --list-dirs agent-socket)
  mkdir -p "$gnupghome" "$(dirname "$expected_sock")"
  chmod 700 "$gnupghome"
  for f in pubring.kbx trustdb.gpg gpg.conf; do
      if [ -e "$HOME/.gnupg/$f" ]; then
          ln -sfn "$HOME/.gnupg/$f" "$gnupghome/$f"
      fi
  done
  rm -f "$runtime/ssh-agent.sock" "$gpg_sock" "$expected_sock"
  ln -sfn "$gpg_sock" "$expected_sock"
  printf '%s\n%s\n' "$runtime" "$gpg_sock"
  REMOTE
  )

  mapfile -t paths <<< "$out"
  remote_runtime="''${paths[0]:-}"
  gpg_sock="''${paths[1]:-}"
  if [ -z "$remote_runtime" ] || [ -z "$gpg_sock" ]; then
      echo "ssh-master: could not determine remote socket paths for $dest" >&2
      exit 1
  fi

  local_agent_sock=''${SSH_AUTH_SOCK:?SSH_AUTH_SOCK not set}
  local_gpg_sock=$(/usr/bin/gpgconf --list-dirs agent-extra-socket)

  exec /usr/bin/ssh \
      -o SessionType=none \
      -o ControlMaster=yes \
      -o ForwardAgent=yes \
      -o ForwardX11=yes \
      -o ControlPersist=no \
      -o ExitOnForwardFailure=yes \
      -o ServerAliveInterval=60 \
      -o ServerAliveCountMax=3 \
      -o ControlPath="$local_runtime/ssh-control-%C" \
      -R "$remote_runtime/ssh-agent.sock:$local_agent_sock" \
      -R "$gpg_sock:$local_gpg_sock" \
      "$dest"
''
