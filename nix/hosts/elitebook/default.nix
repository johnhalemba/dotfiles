# The EliteBook: everything that makes this machine, in one list.
{
  inputs,
  user,
  prefs,
  ...
}:
{
  imports = [
    inputs.disko.nixosModules.disko
    ./disko.nix
    ./hardware-configuration.nix

    # generic Intel laptop bits from nixos-hardware (there's no 840 G7 profile)
    inputs.nixos-hardware.nixosModules.common-cpu-intel
    inputs.nixos-hardware.nixosModules.common-pc-laptop
    inputs.nixos-hardware.nixosModules.common-pc-laptop-ssd

    ../../modules/nixos/base.nix
    ../../modules/nixos/boot.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/dwm.nix
    ../../modules/nixos/hardware.nix
    ../../modules/nixos/virtualisation.nix

    inputs.home-manager.nixosModules.home-manager
  ];

  networking.hostName = "elitebook";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-nix"; # a real file in the way is renamed, not an error
    extraSpecialArgs = { inherit inputs prefs; };
    users.${user} = {
      imports = [
        ../../home
        ../../home/linux.nix
      ];
    };
  };

  # The NixOS release this machine was installed with: never change it afterwards, even when
  # updating (it's not the version you run, it's for state migrations). See nix/README.md.
  system.stateVersion = "26.11";
}
