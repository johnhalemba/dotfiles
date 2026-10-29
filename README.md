# dotfiles

macOS setup for DevOps work (Kubernetes, Flux, Helm, Terraform, Azure). Small on purpose:
one shell, one editor, one terminal. Each tool's config lives in `~/.config` and is symlinked
from this repo with [GNU stow](https://www.gnu.org/software/stow/).

| Package | Links to | What |
|---|---|---|
| `zsh` | `~/.zshenv`, `~/.config/zsh` | zsh via `ZDOTDIR`, starship prompt, fzf/fzf-tab, zoxide, DevOps aliases, production guards, Keychain secrets — see [zsh/.config/zsh/README.md](zsh/.config/zsh/README.md) |
| `direnv` | `~/.config/direnv` | per-directory env + `use_secret`, `use_kube_context`, `use_az_subscription` |
| `nvim` | `~/.config/nvim` | Neovim ≥ 0.12, native `vim.pack`, LSP for Terraform/YAML/Helm/Docker — see [nvim/.config/nvim/README.md](nvim/.config/nvim/README.md) |
| `ghostty` | `~/.config/ghostty` | terminal, melange theme, quick terminal on Ctrl+` |
| `git` | `~/.config/git` | delta pager, sane defaults, global ignore (Terraform plans/state) |

`Brewfile` lists every CLI tool, cask and font the configs expect.

## Install

```sh
git clone git@github.com:johnhalemba/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

The script installs Homebrew + the Brewfile and runs `stow`. Existing files that would be
replaced are moved to `~/.dotfiles-backup/<timestamp>/` (machine-local `local.zsh` and
`git/config.local` are copied back).

## Machine-local, not in the repo

- `~/.config/zsh/local.zsh` — e.g. `OBSIDIAN_VAULT`, `KUBECONFIG`, `PROD_PATTERN` (see `local.zsh.example`)
- `~/.config/git/config.local` — work email, signing key
- secrets — macOS Keychain via `secret-set NAME` (never in files)

## Day to day

```sh
cd ~/dotfiles && git pull && stow --restow zsh direnv nvim ghostty git  # new files
brew bundle --file=~/dotfiles/Brewfile                                   # new tools
brew bundle cleanup --file=~/dotfiles/Brewfile                           # what's installed but not listed
zplugin-update                                                           # zsh plugins
```

Neovim plugins: `:lua vim.pack.update()` — the lockfile `nvim-pack-lock.json` is committed.
