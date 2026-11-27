#!/bin/sh
# Install the melange Plymouth theme (boot splash + disk / TPM PIN prompt) and rebuild the initramfs.
# Needs: plymouth-theme-spinner (pulls in the two-step plugin) and plymouth-plugin-label (text).
# Undo:  sudo plymouth-set-default-theme -R text
set -eu
src="$(cd "$(dirname "$0")" && pwd)/melange"
dst=/usr/share/plymouth/themes/melange

for p in plymouth-plugin-two-step plymouth-plugin-label; do
  rpm -q "$p" >/dev/null 2>&1 || { echo "missing $p: sudo dnf install plymouth-theme-spinner plymouth-plugin-label" >&2; exit 1; }
done

sudo install -d "$dst"
sudo install -m644 "$src"/*.png "$src"/melange.plymouth "$dst"/
# -R: rebuild the initramfs of the running kernel, so the PIN prompt uses the theme on next boot
sudo plymouth-set-default-theme -R melange
echo "Done: $(plymouth-set-default-theme). Reboot to see it; Esc at boot shows the text log."
