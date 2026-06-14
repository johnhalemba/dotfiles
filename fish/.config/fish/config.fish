# Personal shell configuration for Fish

# Homebrew
if test -f /opt/homebrew/bin/brew
    eval (/opt/homebrew/bin/brew shellenv)
end

# XDG base dirs — ensures tools like nushell use ~/.config on macOS
set -gx XDG_CONFIG_HOME "$HOME/.config"
set -gx XDG_DATA_HOME "$HOME/.local/share"
set -gx XDG_CACHE_HOME "$HOME/.cache"

# Environment
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx BAT_THEME "Catppuccin Macchiato"
set -gx BAT_STYLE "numbers,changes"
set -gx LESS '-R --mouse'
set -gx MANPAGER "sh -c 'sed -u -e \"s/\\x1B\\[[0-9;]*m//g; s/.\\x08//g\" | bat -p -l man'"
set -gx PATH "$HOME/.local/bin" $PATH
set -gx PATH $PATH "$HOME/.lmstudio/bin"

# Git pager
if type -q delta
    set -gx GIT_PAGER delta
else
    set -gx GIT_PAGER 'bat --plain --language=diff'
end

# fzf options (Catppuccin Macchiato)
set -gx FZF_DEFAULT_OPTS "--height=40% --layout=reverse --border --info=inline --prompt='  ' --pointer='>' --marker='*' --color=fg:#cad3f5,bg:#24273a,hl:#ed8796 --color=fg+:#cad3f5,bg+:#363a4f,hl+:#ed8796 --color=info:#c6a0f6,prompt:#f5bde6,pointer:#f4dbd6 --color=marker:#f4dbd6,spinner:#f5a97f,header:#8bd5ca,border:#6e738d --bind='ctrl-j:down,ctrl-k:up,ctrl-d:half-page-down,ctrl-u:half-page-up'"
set -gx FZF_CTRL_T_OPTS "--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
set -gx FZF_ALT_C_OPTS "--preview 'eza --color=always --icons=always --git --tree --level=1 {}'"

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

# Shell integrations
fzf --fish | source
zoxide init fish | source

# Minimal native prompt: cwd + git branch (no external prompt process)
set -g __fish_git_prompt_showupstream none
set -g __fish_git_prompt_color_branch magenta
function fish_prompt
    echo -s (set_color blue) (prompt_pwd) (set_color normal) (fish_vcs_prompt)
    echo -n -s (set_color green) '❯ ' (set_color normal)
end

# VS Code shell integration
if test "$TERM_PROGRAM" = vscode
    if type -q code-insiders
        set -l _int (code-insiders --locate-shell-integration-path fish 2>/dev/null)
        test -n "$_int" && source "$_int"
    else if type -q code
        set -l _int (code --locate-shell-integration-path fish 2>/dev/null)
        test -n "$_int" && source "$_int"
    end
end

# tmux auto-attach (skip in nested tmux, VS Code, or non-interactive)
if type -q tmux && test -z "$TMUX" && test -z "$VSCODE_PID" && test "$TERM_PROGRAM" != vscode && status is-interactive
    tmux attach -t default 2>/dev/null; or tmux new-session -s default
end

# Fastfetch
if type -q fastfetch && status is-interactive
    fastfetch
end
