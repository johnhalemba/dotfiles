#!/bin/sh
# Install a Plymouth theme (boot splash + disk / TPM PIN prompt) and rebuild the initramfs.
# Theme: plymouth/meadow (default), or `plymouth/install.sh dusk` / `melange`.
# Needs: plymouth-theme-spinner (pulls in the two-step plugin) and plymouth-plugin-label (text).
# Undo:  sudo plymouth-set-default-theme -R text
set -eu
theme="${1:-meadow}"   # plymouth/<theme>/: meadow (default), dusk or melange
src="$(cd "$(dirname "$0")" && pwd)/$theme"
dst=/usr/share/plymouth/themes/$theme

for p in plymouth-plugin-two-step plymouth-plugin-label; do
  rpm -q "$p" >/dev/null 2>&1 || { echo "missing $p: sudo dnf install plymouth-theme-spinner plymouth-plugin-label" >&2; exit 1; }
done

sudo install -d "$dst"
sudo install -m644 "$src"/*.png "$src/$theme.plymouth" "$dst"/
# -R: rebuild the initramfs of the running kernel, so the PIN prompt uses the theme on next boot
sudo plymouth-set-default-theme -R "$theme"
echo "Done: $(plymouth-set-default-theme). Reboot to see it; Esc at boot shows the text log."
