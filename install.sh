#!/usr/bin/env bash
# Bootstrap a machine, then symlink every package into $HOME with stow.
#   macOS:  Homebrew + Brewfile
#   Fedora: dnf + packages-fedora.txt, plus the x11 package (dwm session, rebuild-suckless)
# SKIP_PACKAGES=1 ./install.sh only links. Safe to re-run.
# Anything already in the way is moved to ~/.dotfiles-backup/<timestamp>/.
set -euo pipefail
shopt -s nullglob dotglob

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
PACKAGES=(zsh direnv nvim ghostty git tmux k9s gowall)
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# ---------- Packages ----------
if [[ $(uname) == Darwin ]]; then
  if [[ -z ${SKIP_PACKAGES:-} ]]; then
    if ! command -v brew >/dev/null; then
      echo "==> Installing Homebrew"
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
    echo "==> brew bundle"
    brew bundle --file="$DOTFILES/Brewfile"
  fi
else
  PACKAGES+=(x11 dms niri vm)  # dwm session, dux-shell theme, niri config, win11 VM commands
  if [[ -z ${SKIP_PACKAGES:-} ]] && command -v dnf >/dev/null; then
    echo "==> dnf copr enable duxlabs/dms duxlabs/dux-repo (dux-shell, quickshell >= 0.3, ghostty)"
    sudo dnf copr enable -y duxlabs/dms
    sudo dnf copr enable -y duxlabs/dux-repo
    echo "==> dnf install (packages-fedora.txt)"
    sudo dnf install -y $(sed 's/#.*//' "$DOTFILES/packages-fedora.txt")
    sudo dnf upgrade -y quickshell   # a Fedora quickshell installed earlier is too old for dux-shell

    echo "==> Third-party repos: RPM Fusion, Brave, VS Code, Docker"
    fedora=$(rpm -E %fedora)
    sudo dnf install -y \
      "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$fedora.noarch.rpm" \
      "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$fedora.noarch.rpm"
    [[ -e /etc/yum.repos.d/brave-browser.repo ]] ||
      sudo dnf config-manager addrepo --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo
    [[ -e /etc/yum.repos.d/docker-ce.repo ]] ||
      sudo dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo
    if [[ ! -e /etc/yum.repos.d/vscode.repo ]]; then
      sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
      printf '%s\n' '[code]' 'name=Visual Studio Code' 'baseurl=https://packages.microsoft.com/yumrepos/vscode' \
        'enabled=1' 'gpgcheck=1' 'gpgkey=https://packages.microsoft.com/keys/microsoft.asc' |
        sudo tee /etc/yum.repos.d/vscode.repo >/dev/null
    fi
    rpm -q ffmpeg >/dev/null || sudo dnf swap -y ffmpeg-free ffmpeg --allowerasing
    sudo dnf install -y intel-media-driver brave-origin code \
      docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker,libvirt "$USER"

    echo "==> Flatpak: Obsidian"
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install -y flathub md.obsidian.Obsidian
  fi
fi

# ---------- Move real files out of the way ----------
# Directories several packages (and other tools) share, or that apps write their own files into
# (k9s config.yaml): created for real, never replaced
# (dms + niri: dux-shell writes its own files next to the linked ones)
SHARED_DIRS=(.config .local .local/bin .config/k9s .config/gowall .config/dms .config/dms/themes .config/niri .config/gtk-3.0 .config/fontconfig .config/fontconfig/conf.d)

# Paths a package links, relative to $HOME: targets <pkg> [subdir]
targets() {
  local f rel
  for f in "$DOTFILES/$1${2:+/$2}"/*; do
    rel=${2:+$2/}${f##*/}
    if [[ " ${SHARED_DIRS[*]} " == *" $rel "* ]]; then
      targets "$1" "$rel"
    else
      echo "$rel"
    fi
  done
}

for d in "${SHARED_DIRS[@]}"; do mkdir -p "$HOME/$d"; done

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
stow --dir="$DOTFILES" --target="$HOME" --restow "${PACKAGES[@]}"

# Keep machine-local files that were backed up
for f in .config/zsh/local.zsh .config/git/config.local; do
  if [[ -e $BACKUP/$f && ! -e $HOME/$f ]]; then
    cp "$BACKUP/$f" "$HOME/$f"
    echo "    restored ~/$f"
  fi
done

mkdir -p "$HOME/.local/state/zsh" "$HOME/.cache/zsh"

echo
echo "==> Done. Open a new terminal window."
echo "    zsh plugins clone on first start; nvim installs plugins, parsers and LSPs on first start."
echo "    Optional: krew-sync, tenv tf install latest && tenv tf use latest"
if [[ $(uname) != Darwin ]]; then
  echo "    suckless: rebuild-suckless   (builds ~/dotfiles/suckless with themes/current.h, installs with sudo)"
fi
if [[ -d $BACKUP ]]; then echo "    Old files: $BACKUP"; fi
