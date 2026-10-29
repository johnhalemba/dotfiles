# Powerful but minimal zsh configuration
# Based on: https://www.github.com/radleylewis/zsh (Radley E. Sidwell-Lewis)
# Adapted for macOS + DevOps tooling (kubectl, flux, helm, terraform, az)
#
# Uses:
#   Plugins:      fast-syntax-highlighting, zsh-autosuggestions,
#                 zsh-history-substring-search, zsh-vi-mode (optional)
#   Prompt:       starship
#   Navigation:   zoxide, fzf, fd
#   CLI tools:    eza, bat, nvim, ripgrep
#   DevOps:       kubectl, kubectx, flux, helm, terraform, az, kubelogin

# Vi keybindings via zsh-vi-mode. Change to 0 for standard (emacs) keys.
ZSH_VI_MODE=1

# =========================================================
# History
# =========================================================

HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE       # " az login -p ..." (leading space) is never saved
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt HIST_REDUCE_BLANKS

# Keep obvious secrets out of the history file, e.g.
#   ARM_CLIENT_SECRET=... terraform plan
#   kubectl create secret generic x --from-literal=password=...
zshaddhistory() {
  emulate -L zsh
  setopt extendedglob
  [[ $1 != *(#i)(password|passwd|secret|token|api_key|apikey)=* ]]
}

# =========================================================
# Shell behaviour
# =========================================================

setopt AUTOCD
setopt NOBEEP
setopt INTERACTIVE_COMMENTS    # allow "# comments" in pasted snippets
setopt NUMERIC_GLOB_SORT       # sort file10 after file9, not after file1

export GPG_TTY=$TTY

# =========================================================
# Smart directory navigation
# =========================================================

(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# =========================================================
# Modular Config Files
# =========================================================

# Completion (Homebrew, kubectl, flux, helm, terraform, az)
source "$ZDOTDIR/completion.zsh"

# fzf key bindings (Ctrl+R, Ctrl+T, Alt+C) — fzf >= 0.48
(( $+commands[fzf] )) && source <(fzf --zsh)

# fzf configuration
source "$ZDOTDIR/fzf.zsh"

# Aliases
source "$ZDOTDIR/aliases.zsh"

# Kubernetes / Flux / Terraform / Azure helpers
source "$ZDOTDIR/devops.zsh"

# Confirmation prompts for changes on production
source "$ZDOTDIR/guard.zsh"

# Secrets from the macOS Keychain
source "$ZDOTDIR/secrets.zsh"

# Custom keybindings
source "$ZDOTDIR/bindings.zsh"

# Plugins and plugin manager
source "$ZDOTDIR/plugins.zsh"

# Prompt/theme
source "$ZDOTDIR/prompt.zsh"

# =========================================================
# User Custom Configurations
# =========================================================

if [[ -f "$ZDOTDIR/local.zsh" ]]; then
  source "$ZDOTDIR/local.zsh"
fi

# Private kubeconfig copy for this window (after local.zsh, which may set KUBECONFIG)
_kube_isolate
