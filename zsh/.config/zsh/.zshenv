# ~/.config/zsh/.zshenv
# Read by every zsh (also scripts), so keep it to cheap exports only.
# PATH lives in .zprofile: on macOS /etc/zprofile runs path_helper,
# which would push anything set here behind /usr/bin.

# ---------- XDG base directories ----------
# Centralizes config/cache/data locations
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

# ---------- Editor ----------
# Default editor used by git, crontab, kubectl edit, etc.
export EDITOR="nvim"
export VISUAL="nvim"

# ---------- Pager ----------
# col -bx strips the backspace formatting macOS man emits, otherwise bat shows garbage
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"

# ---------- Colors ----------
# Tools draw with the terminal's 16 colors, so they follow the Ghostty theme
# (melange dark/light) instead of shipping their own palette.
export BAT_THEME="ansi"     # bat, cat alias, man pages, fzf previews
export K9S_SKIN="melange"   # ~/.config/k9s/skins/melange.yaml

# ---------- Starship ----------
export STARSHIP_CONFIG="$ZDOTDIR/starship.toml"

# ---------- Terraform ----------
# Share downloaded providers between all repos instead of re-downloading per project
export TF_PLUGIN_CACHE_DIR="$XDG_CACHE_HOME/terraform/plugin-cache"

# tenv: download the Terraform version a repo asks for (.terraform-version,
# required_version) automatically on first use
export TENV_AUTO_INSTALL=true

# ---------- Azure CLI ----------
export AZURE_CORE_COLLECT_TELEMETRY=false

# ---------- Homebrew ----------
export HOMEBREW_NO_ANALYTICS=1
