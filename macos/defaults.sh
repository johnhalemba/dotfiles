#!/usr/bin/env bash
# Reproducible macOS system preferences for both personal and company Macs.
# Safe to re-run (idempotent). Replaces GUI tweak tools like TinkerTool.
#
# Environment flags:
#   SKIP_SUDO=1       skip /etc/pam.d/sudo_local (Touch ID for sudo)
#   SKIP_WALLPAPER=1  skip setting the melange wallpaper
set -euo pipefail

if [[ $(uname) != Darwin ]]; then
  echo "macos/defaults.sh: macOS only, skipping."
  exit 0
fi

DOTFILES="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> Applying macOS defaults"

# Close System Settings so cached panes don't overwrite changes
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

# ---------- Keyboard (matches Linux 300/40 repeat + Neovim/tmux ergonomics) ----------
# Fast key repeat (15 = 225ms initial delay, 2 = 30ms repeat rate)
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain KeyRepeat -int 2
# Repeat keys on hold instead of accent popover (essential for Neovim; Polish letters use Right Option)
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
# Tab moves focus across all dialog controls
defaults write NSGlobalDomain AppleKeyboardUIMode -int 2

# Disable text-mangling auto-substitutions
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

# Disable Ctrl+Space / Ctrl+Opt+Space input-source shortcuts so tmux prefix (Ctrl+Space) works
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 '<dict><key>enabled</key><false/></dict>'
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 61 '<dict><key>enabled</key><false/></dict>'

# ---------- Trackpad, Windows & Spaces ----------
# Tap to click
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# Drag any window from anywhere inside it with Ctrl+Cmd+drag (Linux Super+drag feel)
defaults write NSGlobalDomain NSWindowShouldDragOnGesture -bool true

# Keep Spaces in fixed order (do not auto-rearrange by most recent use) and speed up Mission Control
defaults write com.apple.dock mru-spaces -bool false
defaults write com.apple.dock expose-animation-duration -float 0.1

# ---------- Dock (minimal, instant auto-hide) ----------
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.15
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock tilesize -int 48

# ---------- Finder ----------
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Do not clutter network shares or USB drives with .DS_Store files
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Expanded Save/Print panels by default; save locally rather than iCloud
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# ---------- Screenshots ----------
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# ---------- Wallpaper ----------
WALLPAPER="$DOTFILES/wallpapers/melange-night-mountain.jpg"
if [[ -z ${SKIP_WALLPAPER:-} && -f $WALLPAPER ]]; then
  osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$WALLPAPER\"" 2>/dev/null \
    || echo "    wallpaper: skipped (grant Terminal/Ghostty Automation permission for System Events if desired)"
fi

# ---------- Touch ID for sudo (persists across macOS upgrades) ----------
if [[ -z ${SKIP_SUDO:-} ]]; then
  if grep -q 'pam_tid.so' /etc/pam.d/sudo_local 2>/dev/null; then
    echo "==> Touch ID for sudo already enabled"
  else
    echo "==> Enabling Touch ID for sudo (/etc/pam.d/sudo_local)"
    if sudo -n true 2>/dev/null || [[ -t 0 ]]; then
      if [[ -f /etc/pam.d/sudo_local.template ]]; then
        sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local >/dev/null
      else
        printf '%s\n' '# sudo_local: local config file which survives system update' \
          'auth       sufficient     pam_tid.so' | sudo tee /etc/pam.d/sudo_local >/dev/null
      fi
      sudo chmod 444 /etc/pam.d/sudo_local
    else
      echo "    skipped (no interactive TTY for sudo; run: ~/dotfiles/macos/defaults.sh)"
    fi
  fi
fi

# ---------- Apply ----------
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true
killall Dock Finder SystemUIServer cfprefsd 2>/dev/null || true

echo "==> macOS defaults applied."
echo "    Note: key repeat / Ctrl+Space changes may require reopening apps or logging out once."
