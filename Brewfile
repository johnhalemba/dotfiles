# Core macOS packages installed on EVERY Mac (personal and company).
# Layered profiles:
#   Brewfile           (this file) core CLI, terminal, font, minimal shared GUI apps
#   Brewfile.work      DevOps / company Mac (Kubernetes, Flux, Helm, Azure, Terraform)
#   Brewfile.personal  personal Mac extras (Rust, gowall, Claude Code)
#
# Run via:
#   ~/dotfiles/install.sh --profile work      # company Mac (Brewfile + Brewfile.work)
#   ~/dotfiles/install.sh --profile personal  # personal Mac (Brewfile + Brewfile.personal)
#   ~/dotfiles/install.sh --profile both      # everything (default)

# ---------- Shell & CLI ----------
brew "neovim"
brew "eza"
brew "bat"
brew "fd"
brew "fzf"
brew "zoxide"
brew "starship"
brew "ripgrep"
brew "git"
brew "jq"
brew "yq"
brew "direnv"      # per-directory env (.envrc)
brew "git-delta"   # nicer git diff
brew "gh"          # GitHub CLI
brew "stow"        # symlinks this repo into $HOME
brew "tmux"        # config: ~/.config/tmux, sessions via tmux-sessionizer

# ---------- Neovim (LSP servers via Mason need node; treesitter needs the CLI) ----------
brew "node"
brew "tree-sitter-cli"

# ---------- Terminal & font ----------
cask "ghostty"                         # config: ~/.config/ghostty
cask "font-jetbrains-mono-nerd-font"

# ---------- Minimal shared GUI stack ----------
cask "raycast"        # launcher, clipboard history, snippets, keyboard window tiling
cask "bitwarden"      # cross-platform passwords & passkeys
cask "obsidian"       # notes (point OBSIDIAN_VAULT in ~/.config/zsh/local.zsh per Mac)
cask "betterdisplay"  # HiDPI scaling & DDC brightness for external monitors
cask "shottr"         # screenshots, annotations & OCR (Ctrl+Opt+Cmd+O)
