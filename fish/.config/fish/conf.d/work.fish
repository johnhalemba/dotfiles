# Work-specific configuration — only loads for work user
test "$USER" = halemba.jj || return

# Work paths
set -gx PG_REPOS "$HOME/PG_Repositories"
set -gx TMUX_SESSIONIZER_DIRS "$PG_REPOS:$HOME/personal:$HOME/repos:$HOME/dotfiles"
set -gx SSH_AUTH_SOCK "$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock"

# Antigravity / libpq
fish_add_path "$HOME/.antigravity/antigravity/bin"
fish_add_path /opt/homebrew/opt/libpq/bin

# Work aliases
alias repos='cd $PG_REPOS'
alias kgy='kubectl get -o yaml'
alias kaf='kubectl apply -f'
alias kdf='kubectl delete -f'
alias klogs='kubectl logs -f'
alias kctx='kubectx'
alias kns='kubens'
alias kyq='yq eval'

# kubectl completions
if type -q kubectl
    kubectl completion fish | source
end

# Google Cloud SDK
set -l _gcloud_path "/Users/halemba.jj/google-cloud-sdk/path.fish.inc"
if test -f "$_gcloud_path"
    source "$_gcloud_path"
end

# conda — run `conda init fish` once to activate; it writes conf.d/conda.fish
