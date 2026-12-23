{ pkgs }:
''
  #!${pkgs.bash}/bin/bash
  # Wait until ssh-master@<dest> is accepting mux clients on the same
  # ControlPath that sshc uses.
  set -e -x

  dest=$1
  runtime=$2
  ssh=/usr/bin/ssh

  # ssh -TG expands %C without opening a connection.
  socket=""
  while IFS= read -r line; do
      case "$line" in
          controlpath\ *) socket="''${line#controlpath }"; break ;;
      esac
  done < <("$ssh" -TG -o "ControlPath=$runtime/ssh-control-%C" "$dest")

  if [ -z "$socket" ]; then
      echo "ssh-master: could not determine ControlPath for $dest" >&2
      exit 1
  fi

  for ((i = 0; i < 50; i++)); do
      if "$ssh" -o "ControlPath=$socket" -O check "$dest" >/dev/null 2>&1; then
          exit 0
      fi
      ${pkgs.coreutils}/bin/sleep 0.2
  done

  echo "ssh-master: control socket $socket for $dest did not become ready" >&2
  exit 1
''
