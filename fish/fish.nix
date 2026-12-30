{ pkgs, urxvtnotify, fundle }:
{
  enable = true;
  interactiveShellInit = ''
    # Commands to run in interactive sessions can go here
    set fish_greeting
    fish_config theme choose 'fish default'
    fish_add_path "$HOME/.local/bin"
    fish_add_path "$HOME/bin"
    # Fix tide falling through to vi-mode: (remove once tide is fixed)
    set -gx fish_key_bindings fish_default_key_bindings
    set -gx LOCALE_ARCHIVE_2_27 "${pkgs.glibcLocales}/lib/locale/locale-archive"
    set -gx EDITOR vim
    set -gx VISUAL vim
    set -gx LC_ALL en_US.UTF-8
    set -gx LANGUAGE en
    set -gx PYTHONIOENCODING UTF-8
    set -gx NIX_IGNORE_SYMLINK_STORE 1
    set -gx PYTHONSTARTUP $HOME/.pystartup
    set -gx XAUTHORITY $HOME/.Xauthority
    set -gx RUST_SRC_PATH /usr/src/rust/src
    set -gx SYSTEMD_PAGER ""
    set -gx fish_color_autosuggestion 777777
    set -U __done_min_cmd_duration 3000
    set -U __done_notification_command "${urxvtnotify} \$title \$message"
    set -U __done_allow_nongraphical 1
    set -U sponge_purge_only_on_exit true
    direnv hook fish | source
    bind \er history-pager
    bind \eq fish-comment-toggle
    bind \ed kill-bigword
    bind \e\x7f backward-kill-bigword
    bind \eb backward-bigword
    bind \ef forward-bigword
    bind \cx\ce edit_command_buffer
    bind f10 fish-omnibuild
    bind \ew fish-full-path
    bind \e1 fish-sudo-line
    bind \e! fish-sudo-line
    bind \em fish-repeat-last-word
    bind \e. fish-yank-last-arg
    bind \e, 'fish-yank-last-arg --previous-token'
    bind \e/ 'fish-yank-last-arg --next-token'
    bind \ei fish-pager-vim
    bind \eh fish-help-this
    # Update the symlink for the SSH Auth Socket
    if set -q SSH_AUTH_SOCK; and test "$SSH_AUTH_SOCK" != "$HOME/.ssh/ssh_auth_sock"
        ln -sf "$SSH_AUTH_SOCK" "$HOME/.ssh/ssh_auth_sock"
    end
    # Always point Fish to the symlink
    set -gx SSH_AUTH_SOCK "$HOME/.ssh/ssh_auth_sock"
    if test -e "$HOME/.fishrc-local.fish"
        source "$HOME/.fishrc-local.fish"
    end
  '';
  completions = {
    gh-job-log.body = builtins.readFile ./gh-job-log.fish;
    gh-watch.body = builtins.readFile ./gh-watch.fish;
    ssh-service.body = builtins.readFile ./ssh-service.fish;
  };
  functions = {
    # Fish's default title prepends "[hostname]" when connected over SSH.
    # Mirror the default, but leave the hostname out of the title.
    fish_title.body = ''
      set -l command
      if set -q argv[1]
        set command $argv[1]
      else
        # Don't print "fish" because it's redundant
        set command (status current-command)
        if test "$command" = fish
          set command
        end
      end
      echo -- (string sub -l 20 -- $command) (prompt_pwd -d 1 -D 1)
    '';
    fish-help-this.body = ''
      set cmd (commandline -b)
      if test -z "$cmd"
        return
      end
      eval "$cmd --help 2>&1 | vi -"
    '';
    fish-push-line.body = ''
      commandline -f kill-whole-line
      function restore_line --on-event fish_prompt
          commandline -f yank
          functions -e restore_line
      end
    '';
    fish-omnibuild.body = ''
      commandline -r omnibuild
      commandline -f execute
    '';
    fish-full-path.body = builtins.readFile ./fish-full-path.fish;
    fish-sudo-line.body = ''
      fish_commandline_prepend sudo
    '';
    fish-pager-vim.body = ''
      fish_commandline_append ' 2>&1 | vi -'
    '';
    fish-repeat-last-word.body = builtins.readFile ./fish-repeat-last-word.fish;
    fish-yank-last-arg.body = builtins.readFile ./fish-yank-last-arg.fish;
    fish-yank-last-arg-reset = {
      onEvent = [ "fish_prompt" "fish_cancel" ];
      body = "set --erase --global __fish_yank_last_arg_index";
    };
    fish-comment-toggle.body = builtins.readFile ./fish-comment-toggle.fish;
  };
  plugins = [
    { name = "sponge"; src = pkgs.fishPlugins.sponge.src; }
    { name = "tide"; src = pkgs.fishPlugins.tide.src; }
    { name = "bang-bang"; src = pkgs.fishPlugins.bang-bang.src; }
    { name = "done"; src = pkgs.fishPlugins.done.src; }
    { name = "nvm"; src = pkgs.fishPlugins.nvm.src; }
    { name = "fundle"; src = fundle; }
  ];
}
