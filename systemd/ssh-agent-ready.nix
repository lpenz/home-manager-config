{ pkgs }:
''
  #!${pkgs.bash}/bin/bash
  # Wait until the reverse-forwarded agent socket is listening on the remote.
  set -e -x

  dest=$1
  socket=$2/ssh-agent.sock

  for ((i = 0; i < 50; i++)); do
      if /usr/bin/ssh -o BatchMode=yes "$dest" test -S "$socket"; then
          exit 0
      fi
      ${pkgs.coreutils}/bin/sleep 0.2
  done

  echo "ssh-agent: socket $socket for $dest did not become ready" >&2
  exit 1
''
