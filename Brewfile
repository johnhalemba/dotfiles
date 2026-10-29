# brew bundle --file=~/dotfiles/Brewfile   (install.sh runs this)
#
# Third-party taps need `brew trust`. `trusted: true` on a brew/cask line trusts
# only that one formula/cask (not the whole tap) before installing it.

tap "fluxcd/tap"
tap "azure/kubelogin"
tap "terraform-linters/tap"

# ---------- Shell ----------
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
brew "gowall"      # recolor wallpapers to melange (~/.config/gowall)

# ---------- Languages ----------
brew "rustup"      # keg-only, PATH set in .zprofile

# ---------- Neovim (LSP servers via Mason need node; treesitter needs the CLI) ----------
brew "node"
brew "tree-sitter-cli"
cask "claude-code"   # `claude` CLI, used by claudecode.nvim

# ---------- Kubernetes ----------
brew "kubernetes-cli"   # kubectl (+ zsh completion)
brew "kubectx"          # kubectx / kubens
brew "helm"
brew "k9s"
brew "stern"            # multi-pod logs
brew "kustomize"
brew "krew"           # kubectl plugins, see krew-plugins + krew-sync
brew "fluxcd/tap/flux", trusted: true

# ---------- Azure ----------
cask "azure-cli"  # moved from formula to cask
brew "azure/kubelogin/kubelogin", trusted: true  # Entra ID login for AKS

# ---------- Terraform ----------
brew "tenv"  # provides `terraform`; version per repo from .terraform-version
cask "terraform-linters/tap/tflint", trusted: true  # cask from the official tap

# ---------- Terminal + font ----------
cask "ghostty"   # config: ~/.config/ghostty
cask "font-jetbrains-mono-nerd-font"
