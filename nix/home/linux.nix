# home-manager, Linux only: the x11 (dwm), niri, dms and vm stow packages.
{ config, ... }:
let
  dot = "${config.home.homeDirectory}/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dot}/${path}";
  bin =
    pkg: names:
    builtins.listToAttrs (
      map (n: {
        name = ".local/bin/${n}";
        value.source = link "${pkg}/.local/bin/${n}";
      }) names
    );
in
{
  home.file = {
    # dwm session (x11/)
    ".xinitrc".source = link "x11/.xinitrc";
    ".Xresources".source = link "x11/.Xresources";
  }
  // bin "x11" [
    "display-setup"
    "display-watch"
    "dwm-bar-feed"
    "dwm-keys"
    "rebuild-suckless"
  ]
  // bin "dms" [ "dms-theme" ]
  // bin "vm" [
    "win11"
    "win11-create"
  ];

  xdg.configFile = {
    # x11/
    "quickshell".source = link "x11/.config/quickshell";
    "picom".source = link "x11/.config/picom";
    "udiskie".source = link "x11/.config/udiskie";
    "gtk-3.0/gtk.css".source = link "x11/.config/gtk-3.0/gtk.css";
    "gtk-3.0/settings.ini".source = link "x11/.config/gtk-3.0/settings.ini";
    "fontconfig/conf.d/60-nerd-symbols-fallback.conf".source =
      link "x11/.config/fontconfig/conf.d/60-nerd-symbols-fallback.conf";
    # niri/: only these two files, dux-shell writes niri/dms/*.kdl next to them
    "niri/config.kdl".source = link "niri/.config/niri/config.kdl";
    "niri/personal.kdl".source = link "niri/.config/niri/personal.kdl";
    "xdg-desktop-portal/niri-portals.conf".source =
      link "niri/.config/xdg-desktop-portal/niri-portals.conf";
    "xdg-desktop-portal/portals.conf".source = link "niri/.config/xdg-desktop-portal/portals.conf";
    # dms/: the themes; dux-shell keeps its own settings.json next to them
    "dms/themes/dusk.json".source = link "dms/.config/dms/themes/dusk.json";
    "dms/themes/melange.json".source = link "dms/.config/dms/themes/melange.json";
  };
}
