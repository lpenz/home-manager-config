{ pkgs }:

let
  tmuxSshAgentStatus = pkgs.writeScript "tmux-ssh-agent-status" (import ./scripts/tmux-ssh-agent-status.nix { inherit pkgs; });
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
    set-option -g status-right "#(${tmuxSshAgentStatus} #{client_pid}) #h %Y-%m-%d %H:%M"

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

    # Tell tmux to use the static symlink for the agent
    set-environment -g SSH_AUTH_SOCK $HOME/.ssh/ssh_auth_sock

    if-shell 'test -f $HOME/.tmux.conf.local' 'source-file $HOME/.tmux.conf.local'
  '';
}

