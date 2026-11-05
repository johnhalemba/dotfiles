#!/bin/sh
# make DISPLAY known to D-Bus/systemd services (notifications, portals, polkit)
dbus-update-activation-environment --systemd DISPLAY XAUTHORITY
[ -f ~/.Xresources ] && xrdb -merge ~/.Xresources
# Secret Service for secret-set / secret / use_secret (zsh + direnv, via secret-tool)
command -v gnome-keyring-daemon >/dev/null && gnome-keyring-daemon --start --components=secrets >/dev/null
xset r rate 300 40               # snappier key repeat
xset s 600 600                   # blank after 10 minutes
xss-lock -- slock &              # lock on blank and before suspend
#xwallpaper --zoom ~/Pictures/wallpaper.jpg &
picom -b &
# dunst &  (replaced by the Quickshell notification server, section 7.11)
# lxpolkit &  (replaced by the Quickshell polkit agent, PolkitDialog.qml)
udiskie &                        # USB automount
# slstatus &                       # removed again in 7.10, when Quickshell takes over
# Super+Ctrl+Q restarts dwm (windows stay open), Super+Shift+Q logs out
rm -f "$XDG_RUNTIME_DIR/dwm-stop"
while [ ! -e "$XDG_RUNTIME_DIR/dwm-stop" ]; do
  dwm || sleep 1                 # don't spin if dwm crashes on start
done
