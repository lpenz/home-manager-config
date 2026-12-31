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

