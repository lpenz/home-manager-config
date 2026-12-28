{ pkgs }:
''
  #!${pkgs.bash}/bin/bash
  # tmux passes #{client_pid}; the client's environ shows whether it is over
  # SSH/mosh and which agent sockets apply, unlike the tmux server's environ.
  envfile=/proc/$1/environ
  [ -r "$envfile" ] || exit 0

  ssh_conn=""
  sock=""
  gnupghome=""
  while IFS= read -r -d ''' entry; do
      case "$entry" in
          SSH_CONNECTION=*) ssh_conn=1 ;;
          SSH_AUTH_SOCK=*) sock="''${entry#SSH_AUTH_SOCK=}" ;;
          GNUPGHOME=*) gnupghome="''${entry#GNUPGHOME=}" ;;
      esac
  done < "$envfile"

  [ -n "$ssh_conn" ] || exit 0

  if [ -n "$sock" ] && SSH_AUTH_SOCK="$sock" /usr/bin/ssh-add -L >/dev/null 2>&1; then
      printf ' #[fg=green]ssh#[default]'
  else
      printf ' #[fg=red]ssh#[default]'
  fi

  runtime=''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
  gnupghome="''${gnupghome:-$runtime/gnupg-forwarded}"
  if GNUPGHOME="$gnupghome" /usr/bin/gpg-connect-agent --no-autostart 2>/dev/null <<< 'GETINFO version' | grep -q '^D [0-9]'; then
      printf ' #[fg=green]gpg#[default]'
  else
      printf ' #[fg=red]gpg#[default]'
  fi
''
