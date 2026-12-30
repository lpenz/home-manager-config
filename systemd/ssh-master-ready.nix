{ pkgs }:
''
  #!${pkgs.bash}/bin/bash
  # Wait until ssh-master@<dest> is accepting mux clients on its ControlPath
  # and its reverse-forwarded sockets exist.
  set -e -x

  dest=$1
  runtime=$2
  socket="$runtime/ssh-control-%C"
  ssh_mux=(-o BatchMode=yes -o ControlMaster=no -o "ControlPath=$socket" -o ForwardAgent=no -o ForwardX11=no)

  for ((i = 0; i < 50; i++)); do
      if /usr/bin/ssh "''${ssh_mux[@]}" -O check "$dest" >/dev/null 2>&1 && \
         /usr/bin/ssh "''${ssh_mux[@]}" "$dest" /bin/sh -s >/dev/null 2>&1 <<'REMOTE'
  r=''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
  test -S "$r/ssh-agent.sock" &&
      test -S "$r/gpg-agent.sock" &&
      test -S "$(/usr/bin/gpgconf --homedir "$r/gnupg-forwarded" --list-dirs agent-socket)"
  REMOTE
      then
          exit 0
      fi
      ${pkgs.coreutils}/bin/sleep 0.2
  done

  echo "ssh-master: master or forwarded sockets for $dest did not become ready" >&2
  exit 1
''
