{ pkgs }:
''
  #!${pkgs.bash}/bin/bash
  # Remove a stale remote agent socket; remote sshd has StreamLocalBindUnlink=no.
  set -e -x

  dest=$1
  socket=$2/ssh-agent.sock

  /usr/bin/ssh -o BatchMode=yes "$dest" rm -f "$socket"
''
