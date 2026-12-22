# home-manager, Linux only: the x11 (dwm), niri, dms and vm stow packages.
{
  config,
  lib,
  pkgs,
  inputs,
  prefs,
  ...
}:
let
  dms = inputs.dux-shell.packages.${pkgs.stdenv.hostPlatform.system}.default;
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
    # hides the picom package's XDG autostart: .xinitrc starts it for dwm, under Niri it only fails
    "autostart/picom.desktop".source = link "x11/.config/autostart/picom.desktop";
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
    "dms/themes/meadow.json".source = link "dms/.config/dms/themes/meadow.json";
  };

  # The suckless palette for GTK3 (gtk.css imports colors.css; without it every background is
  # undefined and pcmanfm turns see-through) and for the Quickshell bar. Same sed as
  # rebuild-suckless on Fedora. The theme is the one dwm/st are built with (prefs/<host>).
  home.activation.sucklessColors = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    theme=${dot}/suckless/themes/${prefs.SUCKLESS_THEME or prefs.THEME}.h
    if [ -f "$theme" ]; then
      run mkdir -p ${config.xdg.configHome}/gtk-3.0
      run sh -c "sed -n 's/^#define C_\([A-Z0-9_]*\)[[:space:]]*\"\(#[0-9a-fA-F]*\)\".*/@define-color c_\1 \2;/p' '$theme' \
        | tr 'A-Z' 'a-z' > '${config.xdg.configHome}/gtk-3.0/colors.css'"
      run sh -c "{ echo '.pragma library'; \
        sed -n 's/^#define \(C_[A-Z0-9_]*\)[[:space:]]*\(\"#[0-9a-fA-F]*\"\).*/var \1 = \2;/p' '$theme'; \
        } > '${config.xdg.configHome}/quickshell/colors.js'"
    fi
  '';

  # dux-shell's stock niri binds (Mod+F, Mod+Shift+F, workspaces...): config.kdl includes
  # niri/dms/binds.kdl but has none of its own, and dux-shell can leave the file empty on a fresh
  # install. Only written when missing or empty, so dux-shell's own updates to it are kept.
  home.activation.dmsBinds = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [ ! -s ${config.xdg.configHome}/niri/dms/binds.kdl ]; then
      DMS_PRIVESC=sudo run ${lib.getExe' dms "dms"} setup binds </dev/null >/dev/null
    fi
  '';
}
