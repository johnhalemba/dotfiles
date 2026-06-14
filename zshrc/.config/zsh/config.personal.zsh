# Personal shell configuration
# Loaded for all users

if [[ -f "/opt/homebrew/bin/brew" ]] then
  # If you're using macOS, you'll want this enabled
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"

# Add in zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

# Docker CLI completions (fpath must be set before compinit)
fpath=($HOME/.docker/completions $fpath)

# Load completions — only rebuild the dump if it's stale (>24h old); otherwise
# skip the security check with -C for a faster startup.
autoload -Uz compinit
_zcompdump_stale=(~/.zcompdump(N.mh+24))
if (( $#_zcompdump_stale )); then
  compinit
else
  compinit -C
fi
unset _zcompdump_stale

zinit cdreplay -q

# History
HISTSIZE=10000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Vi mode
bindkey -v
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^a' beginning-of-line
bindkey '^e' end-of-line
bindkey '^w' backward-kill-word
export KEYTIMEOUT=1

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --color=always --icons=always --git $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza --color=always --icons=always --git $realpath'
zstyle ':fzf-tab:complete:git-(checkout|switch):*' fzf-preview 'git log --oneline --graph --color=always {1}'

# Aliases
alias ls='eza --color=always --icons=always --git --group-directories-first'
alias ll='eza -la --icons=always --git --header --group-directories-first'
alias lt='eza --tree --icons=always --git --level=2 --group-directories-first'
alias lr='eza -la --icons=always --git --sort=modified'
alias cat='bat'
alias vim='nvim'
alias c='clear'

# Git aliases
alias glog='git log --oneline --graph --decorate --all'
alias gwip='git add -A && git commit -m "wip"'
alias lg='lazygit'

# fzf-powered git helpers
# Fuzzy checkout branch
gcof() {
  local branch
  branch=$(git branch --all --sort=-committerdate | grep -v HEAD | fzf --preview 'git log --oneline --graph --color=always {1}' | sed 's/^[* ]*//' | sed 's|remotes/origin/||')
  [[ -n "$branch" ]] && git checkout "$branch"
}

# Fuzzy search git log and copy commit hash
gfl() {
  git log --oneline --graph --color=always --all | fzf --ansi --preview 'git show --color=always {2}' | awk '{print $2}' | tr -d '\n' | pbcopy && echo "Commit hash copied to clipboard"
}

# Git pager (uses delta if installed, falls back to bat)
if command -v delta &>/dev/null; then
  export GIT_PAGER='delta'
else
  export GIT_PAGER='bat --plain --language=diff'
fi

# bat defaults
export BAT_THEME="Catppuccin Macchiato"
export BAT_STYLE="numbers,changes"

# fzf with Catppuccin Macchiato styling + bat preview for files
export FZF_DEFAULT_OPTS="--height=40% --layout=reverse --border --info=inline --prompt='  ' --pointer='>' --marker='*' --color=fg:#cad3f5,bg:#24273a,hl:#ed8796 --color=fg+:#cad3f5,bg+:#363a4f,hl+:#ed8796 --color=info:#c6a0f6,prompt:#f5bde6,pointer:#f4dbd6 --color=marker:#f4dbd6,spinner:#f5a97f,header:#8bd5ca,border:#6e738d --bind='ctrl-j:down,ctrl-k:up,ctrl-d:half-page-down,ctrl-u:half-page-up'"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --color=always --icons=always --git --tree --level=1 {}'"

# XDG base dirs — ensures tools like nushell use ~/.config on macOS
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"

# Local scripts
export PATH="$HOME/.local/bin:$PATH"

# Shell integrations
# VS Code terminal shell integration (prefer Code Insiders when available)
if [[ "$TERM_PROGRAM" == "vscode" ]]; then
  _vscode_shell_integration=""
  if command -v code-insiders &>/dev/null; then
    _vscode_shell_integration="$(code-insiders --locate-shell-integration-path zsh 2>/dev/null)"
  elif command -v code &>/dev/null; then
    _vscode_shell_integration="$(code --locate-shell-integration-path zsh 2>/dev/null)"
  fi

  if [[ -n "$_vscode_shell_integration" ]] && [[ -r "$_vscode_shell_integration" ]]; then
    source "$_vscode_shell_integration"
  fi
  unset _vscode_shell_integration
fi

export EDITOR='nvim'
export VISUAL='nvim'
export MANPAGER="sh -c 'sed -u -e \"s/\\x1B\\[[0-9;]*m//g; s/.\\x08//g\" | bat -p -l man'"
export LESS='-R --mouse'
eval "$(fzf --zsh)"
eval "$(zoxide init zsh)"

# Added by LM Studio CLI (lms)
export PATH="$PATH:$HOME/.lmstudio/bin"
# End of LM Studio CLI section

# Minimal native prompt: cwd + git branch (no external prompt process)
autoload -Uz vcs_info
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats ' %F{magenta}%b%f'
precmd() { vcs_info }
setopt prompt_subst
PROMPT='%F{blue}%~%f${vcs_info_msg_0_}
%F{green}❯%f '

# Auto-attach tmux (skip in nested tmux, VS Code terminal, or non-interactive shells)
if command -v tmux &>/dev/null && [[ -z "$TMUX" ]] && [[ -z "$VSCODE_PID" ]] && [[ "$TERM_PROGRAM" != "vscode" ]] && [[ $- == *i* ]]; then
  tmux attach -t default 2>/dev/null || tmux new-session -s default
fi

# Fastfetch
fastfetch
