# The dwm X session next to Niri: my dwm/st/dmenu/slock builds (suckless/, colours from
# suckless/themes/<SUCKLESS_THEME or THEME>.h, prefs/<host>), started from the greeter through
# startx + ~/.xinitrc like on Fedora.
{
  pkgs,
  lib,
  prefs,
  ...
}:
let
  suckless = import ../../pkgs/suckless.nix {
    inherit pkgs;
    src = ../../../suckless;
    theme = prefs.SUCKLESS_THEME or prefs.THEME;
  };

  # suckless/session/dwm-session, with startx from the store
  dwm-session = pkgs.writeShellScriptBin "dwm-session" (
    builtins.replaceStrings [ "exec startx " ] [ "exec ${pkgs.xinit}/bin/startx " ] (
      builtins.readFile ../../../suckless/session/dwm-session
    )
  );
  dwm-desktop =
    (pkgs.runCommand "dwm-session-entry" { } ''
      install -Dm644 ${../../../suckless/session/dwm.desktop} $out/share/xsessions/dwm.desktop
      substituteInPlace $out/share/xsessions/dwm.desktop \
        --replace-fail /usr/local/bin/dwm-session ${lib.getExe dwm-session}
    '')
    // {
      providedSessions = [ "dwm" ];
    };
in
{
  # Xorg for startx (rootless, on the VT greetd hands over). No display manager of its own.
  services.xserver = {
    enable = true;
    displayManager.startx.enable = true;
    excludePackages = [ pkgs.xterm ];
  };
  services.libinput.enable = true;
  services.displayManager.sessionPackages = [ dwm-desktop ];

  programs.slock = {
    enable = true; # setuid wrapper
    package = suckless.slock;
  };

  environment.systemPackages =
    (with suckless; [
      dwm
      st
      dmenu
    ])
    ++ [ dwm-session ]
    ++ (with pkgs; [
      quickshell # the dwm bar (~/.config/quickshell)
      picom
      xss-lock
      feh
      maim
      xclip
      xrandr
      xrdb
      xset
      xsetroot
      setxkbmap
      xmessage
    ]);
}
