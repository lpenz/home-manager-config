{ pkgs }:
''
  #!${pkgs.bash}/bin/bash

  set -e -x

  runtime=$2
  gnupghome="$runtime/gnupg-forwarded"
  remote_sock=$(/usr/bin/gpgconf --homedir "$gnupghome" --list-dirs agent-socket)
  local_sock=$(/usr/bin/gpgconf --list-dirs agent-extra-socket)

  exec /usr/bin/ssh \
      -N \
      -o BatchMode=yes \
      -o ExitOnForwardFailure=yes \
      -o ServerAliveInterval=60 \
      -o ServerAliveCountMax=3 \
      -R "$remote_sock:$local_sock" \
      "$1"
''
