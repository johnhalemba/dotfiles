# The desktop: Niri + dux-shell, its login screen, and what dux-shell talks to
# (audio, bluetooth, power profiles, location, accounts), plus fonts and desktop apps.
{
  inputs,
  pkgs,
  user,
  ...
}:
{
  imports = [
    inputs.dux-shell.nixosModules.default
    inputs.dux-greeter.nixosModules.default
  ];

  # ---------- Niri + dux-shell ----------
  programs.niri.enable = true; # session entry, portals (GNOME + GTK), polkit, keyring
  programs.xwayland.enable = true;

  programs.dank-material-shell = {
    enable = true;
    package = inputs.dux-shell.packages.${pkgs.stdenv.hostPlatform.system}.default; # prebuilt
    systemd.enable = true; # dms.service with graphical-session.target (Niri's, not dwm's)
  };

  # The login screen, themed from ~/.config/dms (theme, wallpaper): copied at every boot,
  # so `dms-greeter sync` from the Fedora setup isn't needed. Lists Niri and dwm.
  programs.dms-greeter = {
    enable = true;
    package = inputs.dux-greeter.packages.${pkgs.stdenv.hostPlatform.system}.default; # prebuilt
    compositor.name = "niri";
    configHome = "/home/${user}";
  };

  # ---------- What dux-shell uses ----------
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;
  hardware.bluetooth.enable = true;
  services.power-profiles-daemon.enable = true; # power profiles (tuned-ppd on Fedora)
  services.upower.enable = true; # battery
  services.geoclue2.enable = true; # weather, night mode
  services.accounts-daemon.enable = true; # user picture
  services.udisks2.enable = true; # drives, udiskie
  services.gvfs.enable = true; # trash, phones, network places in file managers
  services.printing.enable = true;
  services.avahi = {
    enable = true; # network printers, .local names (kept on Fedora too)
    nssmdns4 = true;
  };
  services.usbmuxd.enable = true; # iPhone (ifuse)
  # AirDrop-like sharing with the iPhone and Macs over the same Wi-Fi (LocalSend app on both).
  # openFirewall: port 53317 TCP+UDP; without it the laptop just doesn't show up on the phone.
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };

  # ---------- Fonts ----------
  fonts.packages = with pkgs; [
    jetbrains-mono
    nerd-fonts.jetbrains-mono # Ghostty, starship, eza, lualine icons
    nerd-fonts.symbols-only # x11/.config/fontconfig: Nerd symbols as fallback for any font
    noto-fonts
    noto-fonts-color-emoji
  ];

  # ---------- Desktop apps ----------
  programs.firefox.enable = true;
  # Brave Origin, as on Fedora (profile in ~/.config/BraveSoftware/Brave-Origin), as the default
  # browser. In /etc/xdg/mimeapps.list, so ~/.config/mimeapps.list stays writable for apps.
  xdg.mime.defaultApplications = {
    "text/html" = "brave-origin.desktop";
    "x-scheme-handler/http" = "brave-origin.desktop";
    "x-scheme-handler/https" = "brave-origin.desktop";
    "x-scheme-handler/about" = "brave-origin.desktop";
    "x-scheme-handler/unknown" = "brave-origin.desktop";
  };
  environment.systemPackages = with pkgs; [
    ghostty
    brave-origin
    antigravity-hub # the Antigravity desktop app (plain `antigravity` is the IDE)
    vscode
    obsidian
    bitwarden-desktop
    mpv
    zathura
    pcmanfm
    papirus-icon-theme
    bibata-cursors # pick Bibata-Modern-Amber in dux-shell Settings → Appearance → Cursor
    kdePackages.kimageformats
    xwayland-satellite
    wl-clipboard
    udiskie
    brightnessctl
    libimobiledevice
    ifuse
    libva-utils
    ffmpeg
    (texliveBasic.withPackages (
      ps: with ps; [
        latexmk
        collection-langpolish
      ]
    ))
  ];
}
