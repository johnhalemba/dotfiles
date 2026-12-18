# NixOS on the EliteBook

The whole system is described by this repo: `flake.nix` at the root, everything else in `nix/`.
Your configs don't move: home-manager links `zsh/`, `nvim/`, `niri/`, `x11/`… into `$HOME` like
stow did, pointing at the live checkout in `~/dotfiles`, so editing them needs no rebuild.

```
flake.nix                      inputs (nixpkgs unstable, home-manager, disko, dux-shell, dux-greeter)
nix/hosts/elitebook/
  default.nix                  the machine: which modules, hostname, stateVersion
  disko.nix                    disk layout: EFI + LUKS2 + btrfs (@root @home @nix @log)
  hardware-configuration.nix   kernel modules; replace with the generated one at install
nix/modules/nixos/
  base.nix                     Nix settings, user, locale (pl keyboard), zsh, keyring, networking, snapper, docker
  boot.nix                     systemd-boot, Plymouth (dusk), LUKS prompt
  desktop.nix                  Niri + dux-shell + dux-greeter, audio, bluetooth, power, fonts, apps
  dwm.nix                      dwm session: suckless builds, startx from the greeter, slock
  hardware.nix                 firmware, Intel video, fingerprint, Keychron + dock udev rules
  virtualisation.nix           libvirt + swtpm for the Windows 11 VM
nix/home/
  default.nix                  shared with the Macs later: CLI tools + config links
  linux.nix                    Linux links: x11, niri, dms, vm
nix/pkgs/
  suckless.nix                 dwm/st/dmenu/slock from suckless/ (theme: suckless/themes/current.h)
  plymouth-theme.nix           plymouth/<theme> as a package
```

What's different from Fedora: no GRUB theme (systemd-boot, needed for Secure Boot later), no
firewalld (NixOS has its own firewall, ports are opened in Nix, so dux-shell's firewall page stays
empty), no sshd, no Mango/Umbriel, no `install.sh`/`packages-fedora.txt` (both stay for Fedora).

## Installing

Takes about an hour. **Wipes the whole disk.**

1. **Back up** `~` (at least: `~/.config/dms/settings.json`, `~/.ssh`, `~/.local/share/fonts`,
   `~/Documents`, browser profiles, `~/.config/zsh/local.zsh`, `~/.config/git/config.*`), and make
   sure everything in this repo is **committed and pushed**: the installer clones it from GitHub.
2. **BIOS** (F10 at power-on): turn **Secure Boot off** (Advanced → Secure Boot Configuration).
   Keep the TPM on, it's for later.
3. **Boot the installer**: the *minimal* ISO from <https://nixos.org/download> (NixOS 26.11, matching `stateVersion`) on a
   USB stick (`sudo dd if=nixos-minimal-*.iso of=/dev/sdX bs=4M status=progress`), F9 at power-on.
   Wi-Fi: `nmtui`. Polish keys: `sudo loadkeys pl`.
4. **Get the repo and partition** (disko asks for the LUKS passphrase twice):
   ```sh
   nix-shell -p git gh
   gh auth login                                   # private repo: log in with the browser code
   gh repo clone johnhalemba/dotfiles /tmp/dotfiles
   cd /tmp/dotfiles
   sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- \
     --mode destroy,format,mount nix/hosts/elitebook/disko.nix
   ```
5. **Hardware config** (filesystems are disko's, so `--no-filesystems`):
   ```sh
   sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
     > nix/hosts/elitebook/hardware-configuration.nix
   git diff        # usually only a few kernel modules more than mine
   ```
6. **Put the repo where it'll live** and install:
   ```sh
   sudo mkdir -p /mnt/home/janhalemba
   sudo cp -a /tmp/dotfiles /mnt/home/janhalemba/dotfiles
   sudo nixos-install --flake /mnt/home/janhalemba/dotfiles#elitebook   # asks for a root password
   sudo nixos-enter --root /mnt -c 'passwd janhalemba && chown -R janhalemba:users /home/janhalemba'
   reboot
   ```
7. **First login**, in Niri:
   - restore your backups (`local.zsh`, git identities, `~/.ssh`), then `dms-theme` (theme + wallpaper)
   - dux-shell Settings → Appearance → Cursor: Bibata-Modern-Amber
   - `fprintd-enroll` for the fingerprint
   - commit the generated `hardware-configuration.nix`
   - zsh clones its plugins, Neovim its plugins and LSPs on first start (as on Fedora)

If something's broken after a change: pick an older generation in the boot menu (hold Space
while booting). Every `nh os switch` adds one.

## Using it

| What | How |
|---|---|
| apply changes to `nix/` | `nh os switch` (shows what changes, then switches); or `sudo nixos-rebuild switch --flake ~/dotfiles#elitebook` |
| try without making it the boot default | `nh os test` |
| update everything (= `dnf upgrade`) | `nh os switch --update` (updates `flake.lock`; commit it) |
| install a program for good | add it to `environment.systemPackages` (system) or `home.packages` (yours), `nh os switch` |
| use a program once, no install | `nix shell nixpkgs#cowsay` or `nix run nixpkgs#cowsay` |
| find a package / option | `nh search ripgrep`, <https://search.nixos.org/packages>, <https://search.nixos.org/options> |
| roll back | boot menu, or `sudo nixos-rebuild switch --rollback` |
| free space | automatic weekly (`programs.nh.clean`); now: `nh clean all --keep 5` |
| switch the suckless theme | `rebuild-suckless gruvbox` (links the header, then `nh os switch`) |

Nix only sees files git knows about: after creating a file in the repo, `git add` it before
rebuilding (committing isn't needed).

Learning: <https://nixos.org/manual/nixos/stable/> (the manual), <https://nix.dev> (tutorials),
<https://zero-to-nix.com> (flakes), <https://nix-community.github.io/home-manager/options.xhtml>
(home-manager options), and `man configuration.nix`.

## Later

### Secure Boot + TPM2 PIN (like on Fedora)

1. Add [lanzaboote](https://github.com/nix-community/lanzaboote) as a flake input, in
   `boot.nix` replace `boot.loader.systemd-boot.enable = true` with
   `boot.lanzaboote = { enable = true; pkiBundle = "/var/lib/sbctl"; }`, then
   `sudo sbctl create-keys` and `nh os switch`.
2. BIOS: Secure Boot to Setup Mode, boot, `sudo sbctl enroll-keys --microsoft`, Secure Boot on.
3. TPM + PIN: `sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 --tpm2-with-pin=yes /dev/nvme0n1p2`
   (the passphrase stays as a fallback). The initrd (systemd) already handles it.

### nix-darwin on the MacBooks

Add `nix-darwin` as an input and `darwinConfigurations.<name>` next to `nixosConfigurations` in
`flake.nix`, importing `nix/home` through home-manager's darwin module. `homebrew.brews/casks`
in nix-darwin can take over `Brewfile` / `Brewfile.work` / `Brewfile.personal`, and
`system.defaults` most of `macos/defaults.sh`.
