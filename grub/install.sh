#!/bin/sh
# Install a GRUB theme (Fedora, UEFI + Secure Boot) and regenerate grub.cfg.
# Theme: grub/dusk (default), or `grub/install.sh melange`.
# Run as your user; it asks for sudo. /etc/default/grub is backed up first.
# Undo: sudo cp /etc/default/grub.before-melange /etc/default/grub && sudo grub2-mkconfig -o /boot/grub2/grub.cfg
set -eu
theme="${1:-dusk}"   # grub/<theme>/: dusk (default) or melange
src="$(cd "$(dirname "$0")" && pwd)/$theme"
dst=/boot/grub2/themes/$theme

sudo install -d "$dst"
sudo install -m644 "$src"/theme.txt "$src"/background.jpg "$src"/*.png "$src"/*.pf2 "$dst"/

[ -e /etc/default/grub.before-melange ] || sudo cp -a /etc/default/grub /etc/default/grub.before-melange
set_var() {  # set_var NAME VALUE: replace the line, or append it
  if sudo grep -q "^$1=" /etc/default/grub; then
    sudo sed -i "s|^$1=.*|$1=\"$2\"|" /etc/default/grub
  else
    echo "$1=\"$2\"" | sudo tee -a /etc/default/grub >/dev/null
  fi
}
set_var GRUB_TERMINAL_OUTPUT gfxterm
set_var GRUB_THEME "$dst/theme.txt"
set_var GRUB_GFXMODE auto            # firmware's native mode (1920x1080 here)
set_var GRUB_GFXPAYLOAD_LINUX keep   # no mode switch between GRUB and the kernel
set_var GRUB_DISABLE_OS_PROBER true  # single OS (Windows is a VM), don't scan other disks

# Fedora UEFI: /boot/efi/EFI/fedora/grub.cfg is a stub that loads this file; never overwrite the stub
sudo grub2-mkconfig -o /boot/grub2/grub.cfg
echo "Done. Shown when the menu shows: hold Shift (or press Esc) at boot if Fedora hides it."
