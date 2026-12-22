{
  # NixOS (and later nix-darwin) for this repo. Start with nix/README.md.
  #   sudo nixos-rebuild switch --flake ~/dotfiles#elitebook     (or: nh os switch)
  # The configs themselves stay where they are (zsh/, nvim/, niri/, ...): home-manager links
  # them into $HOME like stow did, so editing them needs no rebuild.
  description = "dotfiles: NixOS on the EliteBook, home-manager shared with the Macs later";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # dux-shell (the bar, launcher, notifications...) and its login screen, pinned to a release
    # and on their own nixpkgs: that's what duxlabs' binary cache (nix/modules/nixos/base.nix)
    # has prebuilt. Following our nixpkgs, or their main branch, compiles the Qt runtime locally.
    # New release: change both tags, then `nh os switch --update`.
    dux-shell.url = "github:duxlabs-dev/dux-shell/v2.2.0";
    dux-greeter.url = "github:duxlabs-dev/dux-greeter/v2.2.0";
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      user = "janhalemba";
      # where this repo is checked out: home-manager links point here
      dotfiles = "/home/${user}/dotfiles";
    in
    {
      nixosConfigurations.elitebook = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs user dotfiles;
          # this machine's preferences (theme, ...): prefs/elitebook, see prefs/default
          prefs = import ./nix/lib/prefs.nix ./prefs/elitebook;
        };
        modules = [ ./nix/hosts/elitebook ];
      };

      # nix-darwin hosts go here later (personal + work MacBook), reusing nix/home.

      packages.x86_64-linux =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
        in
        (import ./nix/pkgs/suckless.nix {
          inherit pkgs;
          src = ./suckless;
        })
        // {
          plymouth-meadow = pkgs.callPackage ./nix/pkgs/plymouth-theme.nix {
            theme = "meadow";
            src = ./plymouth/meadow;
          };
        };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree; # nix fmt
    };
}
