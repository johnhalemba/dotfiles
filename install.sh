#!/bin/bash
set -e

# dotfiles bootstrap script
# Installs all prerequisites and stows configs

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> Dotfiles bootstrap: $DOTFILES_DIR"

# --- Homebrew ---
if ! command -v brew &>/dev/null; then
    echo "==> Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
else
    echo "==> Homebrew already installed"
fi

# --- Homebrew packages ---
echo "==> Installing Homebrew formulae..."
brew install \
    neovim \
    tmux \
    stow \
    fzf \
    zoxide \
    eza \
    bat \
    delta \
    lazygit \
    fastfetch \
    oh-my-posh \
    FelixKratz/formulae/borders

echo "==> Installing Homebrew casks..."
brew install --cask \
    kitty \
    nikitabobko/tap/aerospace \
    karabiner-elements \
    font-jetbrains-mono-nerd-font

# --- Stow configs ---
echo "==> Stowing dotfiles..."
cd "$DOTFILES_DIR"
for dir in zshrc nvim tmux kitty aerospace karabiner; do
    if [ -d "$dir" ]; then
        echo "    Stowing $dir..."
        stow --restow "$dir"
    fi
done

# --- tmux plugin manager ---
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
    echo "==> Installing tmux plugin manager..."
    git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi

echo ""
echo "==> Done! Next steps:"
echo "    1. Open AeroSpace.app and grant accessibility permissions"
echo "    2. Open Karabiner-Elements, go to Complex Modifications > Add rule"
echo "       Enable 'Right Command to LCAG' and 'Caps Lock to Ctrl/Esc'"
echo "    3. Open tmux and press prefix+I to install tmux plugins"
echo "    4. Open nvim — Lazy.nvim will auto-install plugins on first launch"
