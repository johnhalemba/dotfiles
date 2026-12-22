#!/usr/bin/env bash
# Bootstrap a machine, then symlink every package into $HOME with stow.
#   macOS:  Homebrew + layered Brewfiles + macos/defaults.sh
#   Fedora: dnf + packages-fedora.txt, plus the x11 package (dwm session, rebuild-suckless)
#
# Usage:
#   ./install.sh [--profile base|work|personal|both] [--skip-packages] [--skip-defaults]
#
# Env flags (also supported): PROFILE, SKIP_PACKAGES=1, SKIP_DEFAULTS=1, SKIP_SUDO=1.
# Safe to re-run. Anything already in the way is moved to ~/.dotfiles-backup/<timestamp>/.
set -euo pipefail
shopt -s nullglob dotglob

if [[ -e /etc/NIXOS ]]; then
  echo "error: on NixOS, home-manager owns the links (nix/README.md): run 'nh os switch' instead" >&2
  exit 1
fi

PROFILE="${PROFILE:-both}"
while (( $# )); do
  case "$1" in
    --profile)
      [[ $# -ge 2 ]] || { echo "error: --profile requires a value (base|work|personal|both)" >&2; exit 1; }
      PROFILE="$2"; shift 2 ;;
    --profile=*)
      PROFILE="${1#*=}"; shift ;;
    --skip-packages)
      SKIP_PACKAGES=1; shift ;;
    --skip-defaults)
      SKIP_DEFAULTS=1; shift ;;
    -h|--help)
      sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *)
      echo "error: unknown option: $1 (try --help)" >&2
      exit 1 ;;
  esac
done

case "$PROFILE" in
  base|work|personal|both) ;;
  *) echo "error: invalid profile '$PROFILE' (expected: base, work, personal, both)" >&2; exit 1 ;;
esac

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
PACKAGES=(zsh direnv nvim ghostty git tmux k9s gowall theme)
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# ---------- Packages ----------
if [[ $(uname) == Darwin ]]; then
  if [[ -z ${SKIP_PACKAGES:-} ]]; then
    if ! command -v brew >/dev/null; then
      echo "==> Installing Homebrew"
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"

    BREWFILES=("$DOTFILES/Brewfile")
    case "$PROFILE" in
      work)     BREWFILES+=("$DOTFILES/Brewfile.work") ;;
      personal) BREWFILES+=("$DOTFILES/Brewfile.personal") ;;
      both)     BREWFILES+=("$DOTFILES/Brewfile.work" "$DOTFILES/Brewfile.personal") ;;
    esac

    for bf in "${BREWFILES[@]}"; do
      echo "==> brew bundle ($(basename "$bf"))"
      brew bundle --file="$bf"
    done
  fi
else
  PACKAGES+=(x11 dms niri vm mango umbriel noctalia)  # dwm session, dux-shell theme, niri config, win11 VM commands, trial sessions
  if [[ -z ${SKIP_PACKAGES:-} ]] && command -v dnf >/dev/null; then
    echo "==> dnf copr enable duxlabs/dms duxlabs/dux-repo (dux-shell, dux-greeter, ghostty)"
    sudo dnf copr enable -y duxlabs/dms
    sudo dnf copr enable -y duxlabs/dux-repo
    echo "==> dnf install (packages-fedora.txt)"
    sudo dnf install -y $(sed 's/#.*//' "$DOTFILES/packages-fedora.txt")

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

    # Terra: only the trial sessions and Bibata cursors. Terra also ships matugen and ghostty, which come from
    # the dux COPRs, so it's limited to its own packages and these.
    if ! rpm -q terra-release >/dev/null; then
      sudo dnf install -y --nogpgcheck --repofrompath "terra,https://repos.fyralabs.com/terra$fedora" terra-release
    fi
    sudo dnf config-manager setopt terra.includepkgs='terra-release*,terra-gpg-keys*,mangowm*,umbriel*,xdg-desktop-portal-umbriel*,bibata-cursor-theme*'
    sudo dnf install -y mangowm umbriel-nightly bibata-cursor-theme   # + Bibata cursors
    sudo dnf install -y intel-media-driver brave-origin code \
      docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker,libvirt,input "$USER"   # input: dux-shell reads input devices
    sudo systemctl enable bluetooth.service tuned-ppd.service   # dux-shell bluetooth + power profiles

    echo "==> Flatpak: Obsidian"
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install -y flathub md.obsidian.Obsidian
  fi
fi

# ---------- Move real files out of the way ----------
# Directories several packages (and other tools) share, or that apps write their own files into
# (k9s config.yaml): created for real, never replaced
# (dms + niri: dux-shell writes its own files next to the linked ones)
SHARED_DIRS=(.config .local .local/bin .config/k9s .config/gowall .config/dms .config/dms/themes .config/niri .config/autostart .config/mango .config/umbriel .config/noctalia .config/noctalia/palettes .config/gtk-3.0 .config/fontconfig .config/fontconfig/conf.d)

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
for f in .config/zsh/local.zsh .config/git/config.local .config/git/config.work .config/git/config.personal; do
  if [[ -e $BACKUP/$f && ! -e $HOME/$f ]]; then
    cp "$BACKUP/$f" "$HOME/$f"
    echo "    restored ~/$f"
  fi
done

mkdir -p "$HOME/.local/state/zsh" "$HOME/.cache/zsh"

# ---------- Linux: dux-shell ----------
# dms.service starts with Niri and Mango only (Fedora installs it disabled). Not with every
# graphical session: Umbriel runs Noctalia instead (umbriel/.config/umbriel/config.toml).
if [[ $(uname) == Linux ]] && command -v dms >/dev/null; then
  echo "==> dux-shell: start with Niri and Mango, meadow theme"
  systemctl --user disable dms.service 2>/dev/null || true  # an older install.sh tied it to every session
  for c in niri mango; do
    dms systemd enable --compositor "$c" ||
      echo "    note: run 'dms systemd enable --compositor $c' after logging in"
  done
  "$HOME/.local/bin/dms-theme" || echo "    note: run dms-theme after logging in"

  # Niri's stock binds (dms/binds.kdl): dux-shell's first start leaves it empty, and an empty
  # one means no focus/workspace keys at all. Fill it from a scratch deploy, keep any others.
  if command -v niri >/dev/null && [[ ! -s $HOME/.config/niri/dms/binds.kdl ]]; then
    tmp=$(mktemp -d)
    HOME=$tmp XDG_CONFIG_HOME=$tmp/.config dms setup headless --compositor niri --no-systemd >/dev/null
    mkdir -p "$HOME/.config/niri/dms"
    cp "$tmp/.config/niri/dms/binds.kdl" "$HOME/.config/niri/dms/"
    rm -rf "$tmp"
  fi

  # Mango's dms/*.conf fragments (dux-shell's, machine-local). `dms setup` won't write them
  # next to the linked config.conf, so deploy into a scratch HOME and copy them over.
  if command -v mango >/dev/null && [[ ! -e $HOME/.config/mango/dms/binds.conf ]]; then
    tmp=$(mktemp -d)
    HOME=$tmp XDG_CONFIG_HOME=$tmp/.config dms setup headless --compositor mango --no-systemd >/dev/null
    cp -r "$tmp/.config/mango/dms" "$HOME/.config/mango/"
    rm -rf "$tmp"
    "$HOME/.local/bin/mango-dwm-binds"
  fi
fi

# ---------- macOS system defaults ----------
if [[ $(uname) == Darwin && -z ${SKIP_DEFAULTS:-} && -x "$DOTFILES/macos/defaults.sh" ]]; then
  "$DOTFILES/macos/defaults.sh"
fi

echo
echo "==> Done. Open a new terminal window."
echo "    zsh plugins clone on first start; nvim installs plugins, parsers and LSPs on first start."
echo "    Optional: krew-sync, tenv tf install latest && tenv tf use latest"
if [[ $(uname) == Darwin ]]; then
  echo "    macOS profile: $PROFILE   (identity: ~/.config/git/config.local, ~/.ssh/config from macos/ssh-config.example)"
else
  echo "    suckless: rebuild-suckless   (builds ~/dotfiles/suckless with themes/current.h, installs with sudo)"
fi
if [[ -d $BACKUP ]]; then echo "    Old files: $BACKUP"; fi
