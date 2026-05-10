# Work-specific shell configuration
# Loaded only for halemba.jj user

# Work repositories path
export PG_REPOS="$HOME/PG_Repositories"

# Add work repos to tmux-sessionizer search paths
export TMUX_SESSIONIZER_DIRS="$PG_REPOS:$HOME/personal:$HOME/repos:$HOME/dotfiles"

# Quick repo navigation
alias repos='cd $PG_REPOS'

# Fuzzy cd into a work repo
repo() {
  local dir
  dir=$(find "$PG_REPOS" -mindepth 1 -maxdepth 1 -type d | sort | fzf --header="Pick a repo" --preview 'eza --color=always --icons=always --git --tree --level=1 {} 2>/dev/null || ls {}')
  [[ -n "$dir" ]] && cd "$dir"
}

# Add work-specific zinit snippets
zinit snippet OMZP::azure
zinit snippet OMZP::kubectl
zinit snippet OMZP::kubectx

# kubectl fzf-tab styling
zstyle ':fzf-tab:complete:kubectl:*' fzf-preview 'kubectl explain {1}'

# Kubectl aliases
alias kgy='kubectl get -o yaml'
alias kaf='kubectl apply -f'
alias kdf='kubectl delete -f'
alias klogs='kubectl logs -f'
alias kctx='kubectx'
alias kns='kubens'
alias kyq='yq eval'

# Fuzzy kubectl helpers
# Pick a pod interactively
kpod() {
  local pod
  pod=$(kubectl get pods --no-headers | fzf --preview 'kubectl describe pod {1}' | awk '{print $1}')
  [[ -n "$pod" ]] && echo "$pod"
}

# Exec into a pod interactively
kexec() {
  local pod
  pod=$(kpod)
  [[ -n "$pod" ]] && kubectl exec -it "$pod" -- "${1:-sh}"
}

# Tail logs of a fuzzy-picked pod
klogf() {
  local pod
  pod=$(kpod)
  [[ -n "$pod" ]] && kubectl logs -f "$pod"
}

# Validate YAML syntax
yaml-lint() {
  yq eval '.' "$1" > /dev/null && echo "✓ Valid YAML: $1" || echo "✗ Invalid YAML: $1"
}

export SSH_AUTH_SOCK=$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/halemba.jj/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/halemba.jj/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/halemba.jj/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/halemba.jj/google-cloud-sdk/completion.zsh.inc'; fi

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/opt/homebrew/Caskroom/miniforge/base/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/opt/homebrew/Caskroom/miniforge/base/etc/profile.d/conda.sh" ]; then
        . "/opt/homebrew/Caskroom/miniforge/base/etc/profile.d/conda.sh"
    else
        export PATH="/opt/homebrew/Caskroom/miniforge/base/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize >>>
