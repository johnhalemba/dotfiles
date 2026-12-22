# Boot: systemd-boot + LUKS passphrase in the meadow Plymouth theme.
# Secure Boot is off for now. Later: lanzaboote (signed boot) + TPM2/PIN unlock, nix/README.md.
# GRUB isn't used, so grub/dusk is for Fedora only (lanzaboote needs systemd-boot).
{ pkgs, ... }:
{
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 15; # generations in the boot menu (each one is a rollback)
    editor = false;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 2; # hold Space for the menu

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # The initrd runs systemd (the only kind left in NixOS): Plymouth draws the LUKS prompt, and
  # TPM2 unlock works later without changes here.
  boot.plymouth = {
    enable = true;
    theme = "meadow";
    themePackages = [
      (pkgs.callPackage ../../pkgs/plymouth-theme.nix {
        theme = "meadow";
        src = ../../../plymouth/meadow;
      })
    ];
  };
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet"
    "splash"
    "udev.log_level=3"
  ];
}
