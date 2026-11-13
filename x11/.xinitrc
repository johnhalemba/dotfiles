#!/bin/sh
# From the greeter (dwm-session) this runs without a login shell: add ~/.local/bin for
# display-setup, dwm-keys, dwm-bar-feed and the rest, and pass it on to dwm and Quickshell
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) PATH="$HOME/.local/bin:$PATH"; export PATH ;; esac
# make DISPLAY known to D-Bus/systemd services (notifications, portals, polkit)
systemctl --user import-environment DISPLAY XAUTHORITY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE PATH
# (dbus-broker activates services with the systemd user environment; the dbus-tools helper
# disappeared in the Fedora 45 upgrade, so it's only used when present)
command -v dbus-update-activation-environment >/dev/null &&
  dbus-update-activation-environment --systemd DISPLAY XAUTHORITY
[ -f ~/.Xresources ] && xrdb -merge ~/.Xresources
# Secret Service for secret-set / secret / use_secret (zsh + direnv, via secret-tool)
command -v gnome-keyring-daemon >/dev/null && gnome-keyring-daemon --start --components=secrets >/dev/null
display-setup                    # dock: monitor above the laptop, clamshell, or laptop only
display-watch &                  # ...and again on monitor plug/unplug or lid open/close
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
