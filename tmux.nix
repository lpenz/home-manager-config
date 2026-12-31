{ pkgs }:

let
  tmuxAgentStatus = pkgs.writeScript "tmux-agent-status" (import ./scripts/tmux-agent-status.nix { inherit pkgs; });
in
{
  enable = true;
  escapeTime = 0;
  keyMode = "vi";
  mouse = false;
  terminal = "screen-256color";
  clock24 = true;
  # shortcut doesn't work with \ in particular
  # shortcut = "\\";

  plugins = with pkgs.tmuxPlugins; [
    sensible
    fingers
    logging
    pain-control
  ];
  extraConfig = ''
    # terminal title
    set-option -g set-titles on
    set-option -g set-titles-string "#W"
    # set-option -g status-right-length 81
    set-option -g status-interval 10
    set-option -g status-right "#(${tmuxAgentStatus} #{client_pid}) #h %Y-%m-%d %H:%M"

    # window names
    set-option -g automatic-rename on
    set-option -g automatic-rename-format "#{pane_title}"
    set-option -g window-status-separator " #[fg=cyan]║#[default] "

    # soften status bar color from harsh green to light gray
    set -g status-style 'bg=#666666,fg=#aaaaaa'

    # vi copy bindings
    bind-key -T copy-mode-vi v send-keys -X begin-selection
    bind-key -T copy-mode-vi y send-keys -X copy-selection

    # Y: copy from cursor to next prompt (excluding the prompt; no-op if none below)
    bind-key -T copy-mode-vi Y {
        set-option -F -p @copy_prompt_abs_y "#{e|+:#{copy_cursor_y},#{e|-:#{history_size},#{scroll_position}}}"
        set-option -F -p @copy_prompt_scroll "#{scroll_position}"
        set-option -F -p @copy_prompt_y "#{copy_cursor_y}"
        set-option -F -p @copy_prompt_x "#{copy_cursor_x}"
        send-keys -X clear-selection
        send-keys -X rectangle-off
        send-keys -X selection-mode char
        send-keys -X begin-selection
        send-keys -X next-prompt
        if-shell -F "#{e|>:#{e|+:#{copy_cursor_y},#{e|-:#{history_size},#{scroll_position}}},#{@copy_prompt_abs_y}}" {
            send-keys -X cursor-left
            send-keys -X copy-selection
            send-keys -X history-bottom
            if-shell -F "#{@copy_prompt_scroll}" { send-keys -F -X -N "#{@copy_prompt_scroll}" scroll-up }
            send-keys -X top-line
            if-shell -F "#{@copy_prompt_y}" { send-keys -F -X -N "#{@copy_prompt_y}" cursor-down }
            if-shell -F "#{@copy_prompt_x}" { send-keys -F -X -N "#{@copy_prompt_x}" cursor-right }
            display-message "Copied #{buffer_size} bytes to next prompt"
        } {
            send-keys -X clear-selection
        }
    }

    # prefix: C-\
    unbind-key C-b
    set-option -g prefix 'C-\'
    bind-key 'C-\' send-prefix

    # prompt navigation (uses OSC 133 marks emitted by fish)
    bind-key -T copy-mode-vi M-k send-keys -X previous-prompt
    bind-key -T copy-mode-vi M-j send-keys -X next-prompt
    bind-key M-k { copy-mode ; send-keys -X previous-prompt }
    bind-key M-j { copy-mode ; send-keys -X next-prompt }

    # Tell tmux to use the static symlink for the agent
    set-environment -g SSH_AUTH_SOCK $HOME/.ssh/ssh_auth_sock

    if-shell 'test -f $HOME/.tmux.conf.local' 'source-file $HOME/.tmux.conf.local'
  '';
}

