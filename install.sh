#!/usr/bin/env bash
# Bootstrap a Mac: Homebrew, Brewfile, then symlink every package into $HOME with stow.
# Safe to re-run. Anything already in the way is moved to ~/.dotfiles-backup/<timestamp>/.
set -euo pipefail
shopt -s nullglob dotglob

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
PACKAGES=(zsh direnv nvim ghostty git)
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# ---------- Homebrew ----------
if ! command -v brew >/dev/null; then
  echo "==> Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"

echo "==> brew bundle"
brew bundle --file="$DOTFILES/Brewfile"

# ---------- Move real files out of the way ----------
# Paths a package links, relative to $HOME: top-level entries, and one level inside .config
targets() {
  local f g
  for f in "$DOTFILES/$1"/*; do
    if [[ ${f##*/} == .config ]]; then
      for g in "$f"/*; do echo ".config/${g##*/}"; done
    else
      echo "${f##*/}"
    fi
  done
}

for pkg in "${PACKAGES[@]}"; do
  while read -r rel; do
    t="$HOME/$rel"
    [[ -e $t || -L $t ]] || continue
    [[ -L $t && $(readlink "$t") == *dotfiles/$pkg/* ]] && continue  # already ours
    mkdir -p "$BACKUP/$(dirname "$rel")"
    mv "$t" "$BACKUP/$rel"
    echo "    backed up ~/$rel"
  done < <(targets "$pkg")
done

# ---------- Link ----------
echo "==> stow ${PACKAGES[*]}"
mkdir -p "$HOME/.config"
stow --dir="$DOTFILES" --target="$HOME" --restow "${PACKAGES[@]}"

# Keep machine-local files that were backed up
for f in .config/zsh/local.zsh .config/git/config.local; do
  if [[ -e $BACKUP/$f && ! -e $HOME/$f ]]; then
    cp "$BACKUP/$f" "$HOME/$f"
    echo "    restored ~/$f"
  fi
done

mkdir -p "$HOME/.local/state/zsh" "$HOME/.cache/zsh" "$HOME/.local/bin"

echo
echo "==> Done. Open a new terminal window."
echo "    zsh plugins clone on first start; nvim installs plugins, parsers and LSPs on first start."
echo "    Optional: krew-sync, tenv tf install latest && tenv tf use latest"
if [[ -d $BACKUP ]]; then echo "    Old files: $BACKUP"; fi
