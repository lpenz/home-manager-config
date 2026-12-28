{ pkgs }:
''
  #!${pkgs.bash}/bin/bash
  # tmux passes #{client_pid}; the client's environ shows whether it is over
  # SSH/mosh and which agent socket applies, unlike the tmux server's environ.
  envfile=/proc/$1/environ
  [ -r "$envfile" ] || exit 0

  ssh_conn=""
  sock=""
  while IFS= read -r -d ''' entry; do
      case "$entry" in
          SSH_CONNECTION=*) ssh_conn=1 ;;
          SSH_AUTH_SOCK=*) sock="''${entry#SSH_AUTH_SOCK=}" ;;
      esac
  done < "$envfile"

  [ -n "$ssh_conn" ] || exit 0
  [ -n "$sock" ] || exit 0

  if SSH_AUTH_SOCK="$sock" /usr/bin/ssh-add -L >/dev/null 2>&1; then
      printf ' #[fg=green]ssh#[default]'
  else
      printf ' #[fg=red]ssh#[default]'
  fi
''
