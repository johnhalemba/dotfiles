# Disk layout, created by disko at install time (nix/README.md, step 4). WIPES the disk.
# Same idea as on Fedora: EFI partition + one LUKS2 container with btrfs subvolumes inside.
#   /boot   1 GiB EFI system partition (systemd-boot keeps every generation's kernel here)
#   /       @root        /home  @home (+ @home-snapshots at /home/.snapshots)
#   /nix    @nix (the store, no snapshots needed)
#   /var/log @log        zram swap instead of a swap partition (nix/modules/nixos/base.nix)
{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/nvme0n1";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        luks = {
          size = "100%";
          content = {
            type = "luks";
            name = "cryptroot";
            # disko asks for the passphrase while formatting. Later: TPM2 + PIN (nix/README.md).
            settings.allowDiscards = true;
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ];
              subvolumes =
                let
                  opts = [
                    "compress=zstd:1"
                    "noatime"
                  ];
                in
                {
                  "@root" = {
                    mountpoint = "/";
                    mountOptions = opts;
                  };
                  "@home" = {
                    mountpoint = "/home";
                    mountOptions = opts;
                  };
                  # snapper's snapshots of /home (services.snapper in base.nix)
                  "@home-snapshots" = {
                    mountpoint = "/home/.snapshots";
                    mountOptions = opts;
                  };
                  "@nix" = {
                    mountpoint = "/nix";
                    mountOptions = opts;
                  };
                  "@log" = {
                    mountpoint = "/var/log";
                    mountOptions = opts;
                  };
                };
            };
          };
        };
      };
    };
  };
}
