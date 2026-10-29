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
| `tmux` | `~/.config/tmux`, `~/.local/bin/tmux-sessionizer` | no plugins; Ctrl+h/j/k/l shared with Neovim, project sessions via fzf + zoxide |
| `k9s` | `~/.config/k9s/skins` | melange skin (selected with `K9S_SKIN`; k9s keeps writing its own `config.yaml`) |
| `gowall` | `~/.config/gowall/config.yml` | `melange-nvim` / `melange-nvim-light` themes for recoloring wallpapers |

## Colors

One palette everywhere: [melange](https://github.com/savq/melange-nvim). Ghostty holds it
(`light:melange-light,dark:melange-dark`, switching with macOS appearance), and the other tools draw
with the terminal's 16 ANSI colors instead of their own themes, so they switch along with it:
Neovim (detects the terminal background), tmux status bar, starship, bat / man / delta
(`BAT_THEME=ansi`), fzf (`--color=16`), eza, k9s skin.

Wallpaper: [`wallpapers/melange-night-mountain.jpg`](wallpapers/melange-night-mountain.jpg), 3440×1440
(ultrawide; 16:9 screens crop the sides). It's `White-Mountain.jpg` from
[gruvbox-wallpapers](https://github.com/AngelJumbo/gruvbox-wallpapers), recolored with
`gowall convert … -t melange-nvim` (output lands in `~/Pictures/gowall`). Set it on every display:

```sh
osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$HOME/dotfiles/wallpapers/melange-night-mountain.jpg\""
```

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

## tmux

Prefix is **Ctrl+Space** (press it twice to send Ctrl+Space to the app, e.g. completion in Neovim).

| Keys | |
|---|---|
| `ts` / `ta` (shell) | project picker / attach to `main` |
| `prefix f` | project picker (fzf over `TMUX_SESSIONIZER_DIRS` + zoxide) → session |
| `prefix s` / `S` / `X` | list sessions / new session / kill session |
| `prefix \|` / `-` / `c` | split right / split down / new window (in current dir) |
| `Ctrl+h/j/k/l` | move between panes **and** Neovim splits |
| `prefix Ctrl+l` / `Ctrl+k` | clear screen / kill line (the keys navigation took) |
| `prefix H/J/K/L` | resize (repeatable) |
| `prefix [` then `v` … `y` | copy mode, select, copy to clipboard |
| `prefix z` / `d` / `r` | zoom pane / detach / reload config |

Each pane gets its own kubeconfig copy (see the zsh README), so `kc`/`kn` in one pane never
switches the cluster in another.

## Day to day

```sh
cd ~/dotfiles && git pull && stow --restow zsh direnv nvim ghostty git tmux k9s gowall  # new files
brew bundle --file=~/dotfiles/Brewfile                                   # new tools
brew bundle cleanup --file=~/dotfiles/Brewfile                           # what's installed but not listed
zplugin-update                                                           # zsh plugins
```

Neovim plugins: `:lua vim.pack.update()` — the lockfile `nvim-pack-lock.json` is committed.
