# =========================================================
# Plugins
# =========================================================

ZPLUGINDIR="${ZDOTDIR:-$HOME/.config/zsh}/plugins"

_zplugin_load() {
  local plugin_path="${ZPLUGINDIR}/${2}"
  if [[ ! -d "$plugin_path" ]]; then
    mkdir -p "$ZPLUGINDIR"
    echo "Installing ${2}..."
    git clone --depth=1 "https://github.com/${1}/${2}" "$plugin_path" \
      || { echo "ERROR: failed to install ${2}" >&2; return 1; }
  fi
  source "${plugin_path}/${2}.plugin.zsh"
}

zplugin-update() {
  local dir
  for dir in "${ZPLUGINDIR}"/*/; do
    echo "Updating ${dir:t}..."
    git -C "$dir" pull --ff-only
  done
}

if (( ZSH_VI_MODE )); then
  _zplugin_load jeffreytse zsh-vi-mode
fi

# fzf-tab: after compinit, before plugins that wrap widgets (autosuggestions, highlighting)
_zplugin_load Aloxaf fzf-tab

# fzf-tab needs the default menu off and group descriptions on
zstyle ':completion:*' menu no
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' switch-group '<' '>'
# Previews
zstyle ':fzf-tab:complete:(cd|__zoxide_z):*' fzf-preview 'eza -1 --color=always --icons $realpath'
zstyle ':fzf-tab:complete:(nvim|vim|bat|less|kubectl-apply):*' fzf-preview \
  '[[ -d $realpath ]] && eza -1 --color=always $realpath || bat --color=always --style=plain --line-range=:200 $realpath'
zstyle ':fzf-tab:complete:kill:argument-rest' fzf-preview 'ps -p $word -o command='

_zplugin_load zsh-users zsh-autosuggestions
_zplugin_load zdharma-continuum fast-syntax-highlighting
# history-substring-search must come after syntax highlighting
_zplugin_load zsh-users zsh-history-substring-search

# Without zsh-vi-mode there is no zvm_after_init hook, so bind directly
(( ZSH_VI_MODE )) || _custom_bindings
