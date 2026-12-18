# Everything that isn't the desktop: Nix itself, the user, locale, shell, networking, snapshots.
{
  pkgs,
  user,
  dotfiles,
  ...
}:
{
  # ---------- Nix ----------
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      user
    ];
    auto-optimise-store = true;
    # prebuilt dux-shell / dux-greeter (their flakes declare this cache too)
    extra-substituters = [ "https://nix-cache.duxlabs.dev" ];
    extra-trusted-public-keys = [ "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0=" ];
  };
  nixpkgs.config.allowUnfree = true; # VS Code, Obsidian, Brave's codecs, firmware

  # nh: friendlier nixos-rebuild (shows what changes) + weekly cleanup of old generations
  programs.nh = {
    enable = true;
    flake = dotfiles;
    clean = {
      enable = true;
      extraArgs = "--keep 10 --keep-since 14d";
    };
  };

  # Prebuilt Linux binaries (Mason's LSPs in Neovim, VS Code extensions, krew plugins) expect
  # /lib64/ld-linux*.so: nix-ld provides it, so they run like on Fedora.
  programs.nix-ld.enable = true;

  # ---------- User ----------
  users.users.${user} = {
    isNormalUser = true;
    description = "Jan Halemba";
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "input" # dux-shell reads input devices
      "docker"
      "libvirtd"
    ];
    # Set at install time with `nixos-install` (it asks for root) and `passwd` (nix/README.md).
  };

  # ---------- Locale: English UI, Polish keyboard, Warsaw ----------
  time.timeZone = "Europe/Warsaw";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings.LC_TIME = "en_GB.UTF-8"; # 24h clock, Monday first
  console.keyMap = "pl";
  services.xserver.xkb.layout = "pl";

  # ---------- Shell ----------
  # zsh config lives in ~/dotfiles/zsh (linked by home-manager). The system zshrc stays out of
  # its way: no second compinit, no prompt.
  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
    promptInit = "";
  };
  environment.pathsToLink = [ "/share/zsh" ]; # completions of system packages

  # Secret Service for secret-tool (secret-set, use_secret in direnv), Brave's passwords;
  # unlocked with the login password through the greeter's PAM.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;

  # ---------- Networking ----------
  networking.networkmanager.enable = true;
  networking.firewall.enable = true; # NixOS's own (not firewalld): ports are opened in Nix
  services.resolved.enable = true;
  # no sshd: nothing logs in to this laptop (same as on Fedora after the trim)

  # ---------- Storage ----------
  zramSwap.enable = true;
  services.fstrim.enable = true;
  services.btrfs.autoScrub.enable = true;
  # hourly snapshots of /home (like snapper on Fedora); / is rebuilt from this repo anyway
  services.snapper.configs.home = {
    SUBVOLUME = "/home";
    ALLOW_USERS = [ user ];
    TIMELINE_CREATE = true;
    TIMELINE_CLEANUP = true;
    TIMELINE_LIMIT_HOURLY = "10";
    TIMELINE_LIMIT_DAILY = "7";
    TIMELINE_LIMIT_WEEKLY = "4";
    TIMELINE_LIMIT_MONTHLY = "0";
    TIMELINE_LIMIT_YEARLY = "0";
  };

  # ---------- Containers ----------
  virtualisation.docker = {
    enable = true;
    daemon.settings."ip-forward-no-drop" = true; # docker/daemon.json on Fedora
  };
}
