{ pkgs }:
''
  #!${pkgs.bash}/bin/bash

  set -x

  exec /usr/bin/ssh \
      -N \
      -o BatchMode=yes \
      -o ExitOnForwardFailure=yes \
      -o ServerAliveInterval=60 \
      -o ServerAliveCountMax=3 \
      -R "$2/ssh-agent.sock:''${SSH_AUTH_SOCK:?SSH_AUTH_SOCK not set}" \
      "$1"
''
