# HP EliteBook 840 G7 (i5-10310U, Intel UHD 620, NVMe, Intel AX201 Wi-Fi).
# Written by hand from the Fedora install. During the NixOS install, replace it with what
#   nixos-generate-config --no-filesystems --root /mnt --show-hardware-config
# prints (nix/README.md, step 5); filesystems come from disko.nix, not from here.
{
  config,
  lib,
  modulesPath,
  ...
}:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "thunderbolt"
    "nvme"
    "usb_storage"
    "sd_mod"
  ];
  boot.kernelModules = [ "kvm-intel" ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
