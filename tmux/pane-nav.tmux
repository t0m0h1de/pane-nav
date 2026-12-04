# pane-nav, tmux side. Source this from tmux.conf after any other Ctrl+h/j/k/l bindings.
# @PANE_NAV@ is the path to the pane-nav command (the Nix module fills it in; otherwise
# replace it, or put pane-nav on the tmux server's PATH and write just `pane-nav`).
#
# Like vim-tmux-navigator: Vim/Neovim and fzf get the key; otherwise move the tmux pane, and at
# tmux's edge let pane-nav move an outer layer (herdr or Rex).
pane_nav_is_vim="ps -o state= -o comm= -t '#{pane_tty}' | grep -iqE '^[^TXZ ]+ +(\\S+/)?g?\\.?(view|l?n?vim?x?|fzf)(diff)?(-wrapped)?$'"
bind-key -n 'C-h' if-shell "$pane_nav_is_vim" 'send-keys C-h' "if -F '#{pane_at_left}' 'run-shell -b \"@PANE_NAV@ left --from tmux\"' 'select-pane -L'"
bind-key -n 'C-j' if-shell "$pane_nav_is_vim" 'send-keys C-j' "if -F '#{pane_at_bottom}' 'run-shell -b \"@PANE_NAV@ down --from tmux\"' 'select-pane -D'"
bind-key -n 'C-k' if-shell "$pane_nav_is_vim" 'send-keys C-k' "if -F '#{pane_at_top}' 'run-shell -b \"@PANE_NAV@ up --from tmux\"' 'select-pane -U'"
bind-key -n 'C-l' if-shell "$pane_nav_is_vim" 'send-keys C-l' "if -F '#{pane_at_right}' 'run-shell -b \"@PANE_NAV@ right --from tmux\"' 'select-pane -R'"
