{ pkgs }:
''
  #!${pkgs.bash}/bin/bash

  set -x

  exec /usr/bin/ssh \
      -o SessionType=none \
      -o ControlMaster=yes \
      -o ForwardAgent=yes \
      -o ForwardX11=yes \
      -o ControlPersist=no \
      -o ExitOnForwardFailure=yes \
      -o ServerAliveInterval=60 \
      -o ServerAliveCountMax=3 \
      -o ControlPath="$2/ssh-control-%C" \
      "$1"
''
