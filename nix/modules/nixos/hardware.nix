# EliteBook specifics: firmware, Intel video, fingerprint, thermals, and the system files that
# Fedora installed by hand (udev/ and systemd/ in this repo).
{ pkgs, ... }:
{
  hardware.enableRedistributableFirmware = true;
  hardware.firmware = [ pkgs.sof-firmware ]; # Intel SOF audio DSP: no sound without it
  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-media-driver ]; # VA-API video decoding
  };

  services.fprintd.enable = true; # fingerprint (enroll: fprintd-enroll)
  services.thermald.enable = true;

  # udev/60-keychron-hid.rules: Keychron Launcher / VIA over WebHID. As a rules package, so it
  # keeps its 60- name (uaccess must come before 73-seat-late; extraRules would be 99-local).
  # systemd/90-dell-dock-lid.rules + the service below: no lid suspend while docked.
  services.udev.packages = [
    (pkgs.writeTextDir "lib/udev/rules.d/60-keychron-hid.rules" (
      builtins.readFile ../../../udev/60-keychron-hid.rules
    ))
    (pkgs.writeTextDir "lib/udev/rules.d/90-dell-dock-lid.rules" (
      builtins.readFile ../../../systemd/90-dell-dock-lid.rules
    ))
  ];
  # systemd/dock-lid-inhibit.service (see the comments there)
  systemd.services.dock-lid-inhibit = {
    description = "Ignore the laptop lid while the Dell WD25TB4 dock is connected";
    bindsTo = [ "sys-subsystem-usb-delldock.device" ];
    after = [ "sys-subsystem-usb-delldock.device" ];
    serviceConfig = {
      ExecStart = ''${pkgs.systemd}/bin/systemd-inhibit --what=handle-lid-switch --mode=block --who="Dell WD25TB4 dock" --why="Clamshell mode: lid closed while docked" ${pkgs.coreutils}/bin/sleep infinity'';
      Restart = "on-failure";
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
    };
  };
}
