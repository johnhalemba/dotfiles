# ~/.config/zsh/.zprofile
# Login shells only (Terminal.app, iTerm2, VS Code all start login shells on macOS).
# Runs after /etc/zprofile (path_helper), so PATH set here keeps its priority.

# ---------- Homebrew ----------
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"   # Apple Silicon
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"      # Intel
fi

# ---------- PATH ----------
typeset -U path  # drop duplicates

path=(
  "$HOME/.local/bin"              # personal scripts
  "${KREW_ROOT:-$HOME/.krew}/bin" # kubectl plugins (krew)
  "$HOMEBREW_PREFIX/opt/rustup/bin" # rustup is keg-only (cargo, rustc via rustup proxies)
  "$HOME/.cargo/bin"              # `cargo install` binaries
  $path
  "$HOME/.docker/bin"            # Docker Desktop (docker, kubectl)
)

export PATH
