{ pkgs }:
''
  #!${pkgs.bash}/bin/bash
  # Prepare the remote forwarding GNUPGHOME and remove a stale forwarded socket;
  # remote sshd has StreamLocalBindUnlink=no.
  set -e -x

  dest=$1
  runtime=$2
  gnupghome="$runtime/gnupg-forwarded"
  sock=$(/usr/bin/gpgconf --homedir "$gnupghome" --list-dirs agent-socket)

  /usr/bin/ssh -o BatchMode=yes "$dest" /bin/sh -s -- "$gnupghome" "$sock" <<'REMOTE'
  set -e -x
  gnupghome=$1
  sock=$2
  mkdir -p "$gnupghome" "$(dirname "$sock")"
  chmod 700 "$gnupghome"
  for f in pubring.kbx trustdb.gpg gpg.conf; do
      if [ -e "$HOME/.gnupg/$f" ]; then
          ln -sfn "$HOME/.gnupg/$f" "$gnupghome/$f"
      fi
  done
  rm -f "$sock"
  REMOTE
''
