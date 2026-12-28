{ pkgs }:
''
  #!${pkgs.bash}/bin/bash
  # Wait until the reverse-forwarded gpg-agent socket is listening on the remote.
  set -e -x

  dest=$1
  runtime=$2
  gnupghome="$runtime/gnupg-forwarded"
  sock=$(/usr/bin/gpgconf --homedir "$gnupghome" --list-dirs agent-socket)

  for ((i = 0; i < 50; i++)); do
      if /usr/bin/ssh -o BatchMode=yes "$dest" test -S "$sock"; then
          exit 0
      fi
      ''${pkgs.coreutils}/bin/sleep 0.2
  done

  echo "gpg-agent: socket $sock for $dest did not become ready" >&2
  exit 1
''
