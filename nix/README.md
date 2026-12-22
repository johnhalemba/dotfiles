# NixOS on the EliteBook

The whole system is described by this repo: `flake.nix` at the root, everything else in `nix/`.
Your configs don't move: home-manager links `zsh/`, `nvim/`, `niri/`, `x11/`… into `$HOME` like
stow did, pointing at the live checkout in `~/dotfiles`, so editing them needs no rebuild.

```
flake.nix                      inputs (nixpkgs unstable, home-manager, disko, dux-shell, dux-greeter)
prefs/elitebook                this machine's preferences (THEME, ...), read by the flake via nix/lib/prefs.nix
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
  suckless.nix                 dwm/st/dmenu/slock from suckless/ (theme: SUCKLESS_THEME or THEME in prefs/elitebook)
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

### Two kinds of change

- **A config file** (`zsh/`, `nvim/`, `niri/`, `ghostty/`, `git/`, …): just edit it. Home-manager
  linked it into `$HOME` pointing at this checkout, so the change is live (niri and Quickshell
  reload on their own, the rest on restart). No rebuild.
- **Anything in `nix/` or `flake.nix`** (packages, services, a new link, a setting): edit, then
  `nh os switch`. It builds, shows what changes, and switches; nothing changes if the build fails.

Nix only sees files git knows about: after creating a file in the repo, `git add` it before
rebuilding (committing isn't needed). Then commit as usual: the repo is the machine.

### Everyday commands

| What | How |
|---|---|
| apply changes to `nix/` | `nh os switch` (or `sudo nixos-rebuild switch --flake ~/dotfiles#elitebook`) |
| try a change, boot default stays the old one | `nh os test` (a reboot undoes it) |
| only check that it builds | `nh os build` |
| use a program once, no install | `nix shell nixpkgs#cowsay` (a shell with it) or `nix run nixpkgs#cowsay` |
| install a program for good | add it to `environment.systemPackages` (`nix/modules/nixos/*.nix`) or `home.packages` (`nix/home/default.nix`), then `nh os switch` |
| find a package / option | `nh search ripgrep`, <https://search.nixos.org/packages>, <https://search.nixos.org/options> |
| look up a value in the config | `nh os repl`, then e.g. `config.networking.hostName` |
| list generations | `nh os info` |
| change the theme | `theme dusk` (sets THEME in `prefs/elitebook`, then dux-shell, Ghostty, `nh os switch`); dwm/st only: `rebuild-suckless gruvbox` |

Avoid `nix profile install`, `nix-env -i` and hand edits in `/etc`. They work, but they live
outside the repo, so a reinstall won't have them. Put it in Nix instead.

### Updating (= `dnf upgrade`)

```sh
cd ~/dotfiles
nh os switch --update          # newest nixpkgs, home-manager, nixos-hardware, disko
git commit -m "nix: update" flake.lock
```

- `flake.lock` pins every input to an exact commit: nothing updates until you run this, and the
  same lock gives the same system. `nh os switch -U nixpkgs` updates just one input.
- nixpkgs here is **unstable** (rolling, like Fedora's latest): update every week or two. Long
  gaps mean bigger jumps.
- The diff `nh` prints shows what moved. If `linux` is in it, reboot to run the new kernel.
- **dux-shell / dux-greeter** are pinned to a release tag in `flake.nix` (so duxlabs' binary
  cache has them prebuilt). New release: change both `v2.2.0` tags, then
  `nh os switch -U dux-shell -U dux-greeter`.
- An update broke something? `git checkout flake.lock && nh os switch` goes back to the old
  versions. Or roll back (below) and try the update again in a few days.

### When something breaks

- **Roll back the system**: `nh os rollback`, or hold **Space** at boot and pick an older
  generation (the last 15 are listed). The repo still has the change: fix or revert it there,
  then `nh os switch`.
- **Get a file in `~` back**: `/home` is snapshotted hourly (10 hourly, 7 daily, 4 weekly).
  `snapper -c home list`, then copy from `/home/.snapshots/<number>/snapshot/janhalemba/…`.
- **Look around**:
  - `systemctl --failed` and `systemctl --user --failed`: what didn't start
  - `journalctl -b -p err`: this boot's errors (D-Bus "Ignoring duplicate name" lines are harmless)
  - `niri validate`: the niri config
  - `dms doctor`: dux-shell
- **Configs missing** (plain zsh, bare nvim, shortcuts gone): check
  `systemctl status home-manager-janhalemba` (it links everything at boot and on every switch),
  then `nh os switch`. A real file where a link should go is renamed to `*.before-nix`.

### Good to know

- **Don't run `install.sh` here** (it now refuses): it's for macOS and Fedora. Once it moved all
  the home-manager links away.
- **Made on the machine, not in the repo**:
  - `~/.config/dms/settings.json` (dux-shell settings): back it up.
  - `~/.config/niri/dms/*.kdl` (dux-shell's parts of the niri config). If `binds.kdl` is empty,
    a switch fills it with dux-shell's stock shortcuts (Mod+F maximizes the column,
    Mod+Shift+F is fullscreen). Your own go in `niri/.config/niri/personal.kdl`, which wins.
  - `~/.config/gtk-3.0/colors.css` and Quickshell's `colors.js`: rewritten from
    the suckless theme in `prefs/elitebook` on every switch.
- **Linux binaries from the internet** (Mason's LSPs, VS Code extensions) run thanks to
  `nix-ld`. If one needs a library that isn't there, add it to `programs.nix-ld.libraries`.
- **Disk space** is freed automatically: a weekly `nh clean` keeps 10 generations / 14 days.
  To free it now: `nh clean all --keep 5`.
- `system.stateVersion` / `home.stateVersion` stay `26.11` forever. They aren't the version you
  run.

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
