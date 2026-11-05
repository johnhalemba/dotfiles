# Better ls
alias ls='eza --icons auto'

# Detailed listing
alias ll='eza -lh --icons --git'

# Detailed listing including hidden files
alias la='eza -lah --icons auto --git'

# Tree view
alias tree='eza --tree --icons auto'

# Reuse ls completions for eza (avoids defining a separate completion function)
compdef eza=ls

# Better cat (no pager, behaves like cat for short and long files)
alias cat='bat --paging=never'

# =========================================================
# Core utilities
# =========================================================

# grep is intentionally NOT aliased to rg: flags differ (rg -r = replace),
# which breaks commands pasted from docs/runbooks. Use rg directly.
alias diff='diff --color=auto'
alias df='df -h'

# =========================================================
# Navigation
# =========================================================

alias -- -='cd -'  # -- prevents - being parsed as a flag; cd - jumps to previous directory
# =========================================================
# Editor
# =========================================================

alias vim='nvim'

# =========================================================
# tmux
# =========================================================

alias ts='tmux-sessionizer'              # pick a project -> session (prefix f inside tmux)
alias ta='tmux new-session -A -s main'   # attach to "main", create it if needed

# =========================================================
# Git
# =========================================================

alias glog='PAGER="less -F -X" git log'                              # -F quit if one screen, -X no clear on exit
alias gadog='PAGER="less -F -X" git log --all --decorate --oneline --graph'
alias gd='git diff'
alias gds='git -c delta.side-by-side=true diff'                     # side-by-side diff (delta)

# =========================================================
# OS-specific
# =========================================================

if [[ $OSTYPE == darwin* ]]; then
  alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder'
else
  # pbcopy/pbpaste like on macOS: Wayland (wl-clipboard) or X11 (xclip)
  if [[ -n $WAYLAND_DISPLAY ]] && (( $+commands[wl-copy] )); then
    alias pbcopy='wl-copy' pbpaste='wl-paste --no-newline'
  elif (( $+commands[xclip] )); then
    alias pbcopy='xclip -selection clipboard -in' pbpaste='xclip -selection clipboard -out'
  fi
  alias flushdns='resolvectl flush-caches'
fi
alias pbjq='pbpaste | jq'  # pretty-print JSON from the clipboard
