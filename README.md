# dotfiles

macOS and Fedora (dwm) setup for DevOps work (Kubernetes, Flux, Helm, Terraform, Azure). Small on purpose:
one shell, one editor, one terminal. Each tool's config lives in `~/.config` and is symlinked
from this repo with [GNU stow](https://www.gnu.org/software/stow/).

**NixOS**: `flake.nix` + `nix/` describe the EliteBook as a NixOS system (Niri + dux-shell, dwm),
with home-manager linking the same configs instead of stow. Install guide and daily use:
[nix/README.md](nix/README.md). The Fedora and macOS instructions below stay valid.

| Package | Links to | What |
|---|---|---|
| `zsh` | `~/.zshenv`, `~/.config/zsh` | zsh via `ZDOTDIR`, starship prompt, fzf/fzf-tab, zoxide, DevOps aliases, production guards, Keychain secrets — see [zsh/.config/zsh/README.md](zsh/.config/zsh/README.md) |
| `direnv` | `~/.config/direnv` | per-directory env + `use_secret`, `use_kube_context`, `use_az_subscription` |
| `nvim` | `~/.config/nvim` | Neovim ≥ 0.12, native `vim.pack`, LSP for Terraform/YAML/Helm/Docker — see [nvim/.config/nvim/README.md](nvim/.config/nvim/README.md) |
| `ghostty` | `~/.config/ghostty` | terminal, meadow theme (dusk and melange kept), quick terminal on Ctrl+` |
| `git` | `~/.config/git` | delta pager, sane defaults, global ignore (Terraform plans/state) |
| `tmux` | `~/.config/tmux`, `~/.local/bin/tmux-sessionizer` | no plugins; Ctrl+h/j/k/l shared with Neovim, project sessions via fzf + zoxide |
| `k9s` | `~/.config/k9s/skins` | `palette` skin: the terminal's ANSI colours (selected with `K9S_SKIN`; k9s keeps writing its own `config.yaml`) |
| `gowall` | `~/.config/gowall/config.yml` | `meadow` / `meadow-light`, `dusk` / `dusk-light` and `melange-nvim` / `melange-nvim-light` themes for recoloring wallpapers |
| `x11` (Linux only) | `~/.xinitrc`, `~/.Xresources`, `~/.local/bin/{rebuild-suckless,dwm-keys,dwm-bar-feed,display-setup,display-watch}`, `~/.config/{quickshell,picom,udiskie}`, GTK 3 `gtk.css`/`settings.ini`, fontconfig Nerd Font fallback | dwm session started with `startx`, its Quickshell bar and desktop bits |
| `niri` (Linux only) | `~/.config/niri/{config.kdl,personal.kdl}` | Niri, Wayland session next to dwm; `dms/` next to it is dux-shell's, generated |
| `dms` (Linux only) | `~/.config/dms/themes/{meadow,dusk,melange}.json`, `~/.local/bin/dms-theme` | meadow / dusk / melange themes for [dux-shell](https://github.com/duxlabs-dev/dux-shell) (dux-shell keeps writing its own `settings.json`) |
| `mango` (Linux, trial) | `~/.config/mango/config.conf`, `~/.local/bin/mango-dwm-binds` | [Mango](#trial-sessions-mango-and-umbriel-linux) with dux-shell; `dms/` next to it is dux-shell's |
| `umbriel` (Linux, trial) | `~/.config/umbriel/config.toml` | [Umbriel](#trial-sessions-mango-and-umbriel-linux), started with Noctalia |
| `noctalia` (Linux, trial) | `~/.config/noctalia/{theme.toml,palettes/{Dusk,Melange}.json}` | dusk for the Noctalia shell (Umbriel session) |

`suckless/` is not a stow package: it holds the sources of my dwm, st, dmenu and slock
builds (upstream + one commit per patch, imported with their full history), and `suckless/themes/`
the shared colour header. See [Suckless builds](#suckless-builds-linux).

## Colors

One palette everywhere: **meadow**, taken from the wallpaper pair (night: deep navy background,
glowing mint-green accent; day: pale green-white background, meadow-green accent, sky blue). The
earlier palettes, **dusk** and [melange](https://github.com/savq/melange-nvim), are kept next to it
everywhere and can be switched back per tool. On Linux, st, dwm, dmenu and slock are compiled with
the same values (`suckless/themes/meadow.h`). Ghostty holds it
(`light:meadow-light,dark:meadow-dark`, switching with the system appearance), and the other tools
draw with the terminal's 16 ANSI colors instead of their own themes, so they switch along with it:
tmux status bar, starship, bat / man / delta (`BAT_THEME=ansi`), fzf (`--color=16`), eza, k9s skin
(ANSI 13, the mint green, is the accent). Neovim uses `colors/meadow.lua`, the same palette drawn
by mini.base16, and picks dark/light from the terminal background. The same values are in
dux-shell (`dms/.config/dms/themes/meadow.json`, which also colours Niri borders) and Plymouth
(`plymouth/meadow`). GRUB and Noctalia (Fedora only) still have dusk and melange.

Wallpapers: [`wallpapers/meadow-night.jpg`](wallpapers/meadow-night.jpg) and
[`wallpapers/meadow-day.jpg`](wallpapers/meadow-day.jpg), 3240×2160, the same scene at night and by
day. `dms-theme` sets the one matching dux-shell's dark/light mode, `macos/defaults.sh` the one
matching macOS appearance (run either again after switching). The dusk one,
[`wallpapers/dusk-ribbons.jpg`](wallpapers/dusk-ribbons.jpg), 5000×2813, is Microsoft's
"Premium Performance" Windows theme (the `.deskthemepack` inside the Store `.msix`, converted to
JPEG). The melange one, [`wallpapers/melange-night-mountain.jpg`](wallpapers/melange-night-mountain.jpg)
(3440×1440), is `White-Mountain.jpg` from
[gruvbox-wallpapers](https://github.com/AngelJumbo/gruvbox-wallpapers), recolored with
`gowall convert … -t melange-nvim` (output lands in `~/Pictures/gowall`). Set one on every Mac
display:

```sh
osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$HOME/dotfiles/wallpapers/meadow-night.jpg\""
```

### Per machine: `theme` and `prefs/<hostname>`

Each machine's choices live in `prefs/<hostname>` (`hostname -s`; template and docs in
[`prefs/default`](prefs/default)), committed like any other config, so the laptop and the work Mac
can differ and a reinstall gets them back:

```sh
theme              # apply this machine's prefs (after editing the file, or a git pull)
theme dusk         # set THEME=dusk and apply everywhere
theme --list       # meadow, dusk, melange; * marks the one set
```

| Key | What it sets |
|---|---|
| `THEME` | everything: Ghostty, Neovim, dux-shell and wallpaper, dwm/st/dmenu/slock and GTK colours, boot screen |
| `SUCKLESS_THEME` | dwm/st/dmenu/slock only, if they should differ (also `kanagawa`, `gruvbox`); `rebuild-suckless <name>` sets it |
| `FONT_SIZE` | Ghostty font size |

How each tool gets it: Ghostty includes `~/.config/dotfiles/ghostty.conf`, which `theme` writes;
Neovim reads the file at start; `theme` runs `dms-theme` on Linux and sets the wallpaper on macOS.
On NixOS the flake reads the file (`nix/lib/prefs.nix`), so dwm, GTK and Plymouth follow it, and
`theme` finishes with `nh os switch` (`--no-switch` skips that). On Fedora it runs
`rebuild-suckless`; GRUB and Plymouth there still use `grub/install.sh` / `plymouth/install.sh`.

`Brewfile` (core), `Brewfile.work` (Kubernetes/Flux/Azure/Terraform) and `Brewfile.personal` (Rust/gowall/Claude Code) list every CLI tool, minimal GUI cask and font the configs expect.

## Install

```sh
git clone git@github.com:johnhalemba/dotfiles.git ~/dotfiles
~/dotfiles/install.sh --profile personal   # personal Mac (Brewfile + Brewfile.personal)
~/dotfiles/install.sh --profile work       # company Mac  (Brewfile + Brewfile.work)
~/dotfiles/install.sh                      # both profiles (default) or Fedora
```

On macOS the script installs Homebrew, runs `brew bundle` for the chosen `--profile` (`base`, `work`,
`personal`, or `both`), links configs with `stow`, and applies `macos/defaults.sh` (`--skip-packages`
and `--skip-defaults` skip either step). On Fedora it runs `dnf install` with
`packages-fedora.txt` and adds the `x11` package. Existing files that would be
replaced are moved to `~/.dotfiles-backup/<timestamp>/` (machine-local `local.zsh` and
`git/config.{local,work,personal}` are copied back). On Fedora it also adds RPM Fusion, Brave, VS Code and Docker
repos, installs those apps and Obsidian (Flathub), and puts you in the `docker` and `libvirt` groups.

## macOS: personal and company setup

Both Macs share the same minimal core (`Brewfile`: CLI tools, Ghostty, JetBrainsMono Nerd Font,
Raycast, Obsidian, BetterDisplay, Shottr) and `macos/defaults.sh` (fast key repeat matching
Linux, no press-and-hold for Neovim, `Ctrl+Space` freed for tmux, minimal auto-hide Dock, Finder
hidden files/path bar/list view, `Ctrl+Cmd+drag` window move, screenshots in `~/Pictures/Screenshots`,
meadow wallpaper matching the appearance, and Touch ID for `sudo` via `/etc/pam.d/sudo_local`). Bitwarden stays in
`Brewfile.personal` (with its SSH Agent enabled via `local.zsh`) so personal credentials never touch
the company Mac.

- **Company Mac bootstrap**:
  1. `~/dotfiles/install.sh --profile work` (add `SKIP_SUDO=1` if Touch ID `sudo` isn't allowed).
  2. Copy `~/.config/git/config.local.example` → `~/.config/git/config.local` with your work email.
     If you also push to `~/dotfiles` from the company Mac, copy `config.personal.example` →
     `config.personal` so `~/dotfiles` and `~/personal/` keep your personal email.
  3. Set up SSH keys using `macos/ssh-config.example` → `~/.ssh/config` (`chmod 600 ~/.ssh/config`).
  4. Point `OBSIDIAN_VAULT` in `~/.config/zsh/local.zsh` to a local work vault (if used).
  5. Open Raycast → **Import Settings & Data** → select `macos/raycast.rayconfig` (password-encrypted
     export; swap `;mail` / work app bindings afterwards if needed) and turn off Spotlight's
     `Cmd+Space` shortcut in System Settings.

### Raycast shortcuts (`Thumb` = `Ctrl+Opt+Cmd`)

Your Keychron V10 Max thumb key immediately right of the left spacebar sends `Ctrl+Opt+Cmd`
(`keychron/v10-max-universal.json`). On the built-in MacBook keyboard, press the three adjacent
bottom-left keys (`Ctrl+Opt+Cmd`). `Thumb+O` stays reserved for **Shottr OCR**.

| Keys | Action |
|---|---|
| `Cmd+Space` / `Cmd+Shift+V` | Raycast launcher / Clipboard History |
| `Thumb+H` / `L` / `K` / `J` | Left / Right / Top / Bottom Half |
| `Thumb+U` / `I` / `N` / `M` | Top-Left / Top-Right / Bottom-Left / Bottom-Right Quarter |
| `Thumb+1` / `2` / `3` | First / Center / Last Third (ultrawide) |
| `Thumb+4` / `5` | First Two Thirds / Last Two Thirds (ultrawide) |
| `Thumb+Return` / `C` / `Backspace` | Maximize (or Almost Maximize) / Center / Restore |
| `Thumb+←` / `→` | Previous / Next Display |
| `Thumb+=` / `-` | Make Larger / Make Smaller |
| `Thumb+T` / `B` / `V` | Ghostty / Browser / Obsidian (Vault) |
| `Thumb+S` / `E` / `F` | Teams (or Discord) / Outlook (or Mail) / Finder |
| `Thumb+D` / `.` | Toggle Dark–Light Appearance (meadow) / Raycast Notes |
| `Thumb+O` | Shottr OCR (not bound in Raycast) |

To update the saved export after changing Raycast settings: **Export Settings & Data** (encrypted)
and replace `macos/raycast.rayconfig`.

## Fresh Fedora install: restore checklist

In order, on a fresh Fedora (minimal / Everything install is fine). Each step links its section.

1. **Before wiping** (not in git): copy `~/.ssh/id_ed25519*`, `~/.gnupg`, the Obsidian vault,
   `~/.config/dms/settings.json` (dux-shell settings) and any `local.zsh` / `config.local` to a
   USB stick or cloud drive. Write down the secrets kept in the keyring (`WIN11_PASSWORD`, …).
2. SSH key back in `~/.ssh` (`chmod 600 ~/.ssh/id_ed25519`), then
   `sudo dnf install -y git && git clone git@github.com:johnhalemba/dotfiles.git ~/dotfiles && ~/dotfiles/install.sh`.
3. `chsh -s /bin/zsh`, log out and back in (also picks up the new groups).
4. Not packaged on Fedora: starship, gowall, kubectl, flux, tenv, kubelogin, tflint, krew
   (top of `packages-fedora.txt`).
5. `rebuild-suckless` — dwm, st, dmenu, slock, the dwm session files, bar and GTK palettes.
6. Login screen: [dux-greeter](#login-dux-greeter-linux) (`dms-greeter enable && dms-greeter sync`, `set-default graphical.target`, check the SELinux label).
7. Boot: `~/dotfiles/grub/install.sh`, `~/dotfiles/plymouth/install.sh`.
8. System files: [dock lid rules](#displays-dock-and-clamshell-linux), [Keychron udev rule](#keychron-linux) (command in the file),
   [docker/daemon.json](#windows-11-vm-linux), then the [trimmed services](#services-trimmed-linux) commands.
9. dux-shell settings: restore `settings.json` from step 1, or run `dms-theme` ([Niri + dux-shell](#niri--dux-shell-linux)).
10. Secrets: `secret-set NAME` for each one; `git/config.local` and `zsh/local.zsh` from step 1.
11. Windows VM if wanted: ISOs into `/var/lib/libvirt/images`, `win11-create`.

## Machine-local, not in the repo

- `~/.config/zsh/local.zsh` — e.g. `OBSIDIAN_VAULT`, `KUBECONFIG`, `PROD_PATTERN` (see `local.zsh.example`)
- `~/.config/git/config.local` — machine-wide override (company email, signing key; see `config.local.example`)
- `~/.config/git/config.work` / `config.personal` — directory-scoped overrides for `~/work/` and `~/personal/` + `~/dotfiles/`
- `~/.ssh/config` — per-Mac SSH config with Keychain support (see `macos/ssh-config.example`)
- secrets — `secret-set NAME` (never in files): macOS Keychain, on Linux the Secret Service through
  `secret-tool` (gnome-keyring, started from `.xinitrc`)

## Suckless builds (Linux)

```sh
rebuild-suckless            # build + sudo make install dwm st dmenu slock with themes/current.h
rebuild-suckless gruvbox    # switch theme (meadow, dusk, melange, kanagawa, gruvbox), rebuild everything
```

It also writes the palette for the Quickshell bar (`~/.config/quickshell/colors.js`) and GTK
(`~/.config/gtk-3.0/colors.css`). `Super+Ctrl+Q` restarts dwm with the new build.

Each tool keeps its patches as separate commits, so `git log -- suckless/dwm` shows them and
`git revert <commit>` drops one. Change a setting in `config.h`, rebuild, commit. Following
upstream (pulls only the new upstream commits into the subdirectory):

```sh
git fetch https://git.suckless.org/dwm master && git merge -X subtree=suckless/dwm FETCH_HEAD
```

## Boot: GRUB theme (Linux)

`grub/dusk/`: dusk GRUB theme (JetBrains Mono, the wallpaper scaled to 1920×1080, blurred and
darkened, pink selection; `grub/melange/` is the melange one). `grub/install.sh [dusk|melange]`
copies it to `/boot/grub2/themes/<theme>`, switches
GRUB to `gfxterm` and regenerates `grub.cfg` (backup: `/etc/default/grub.before-melange`).
Password for editing entries / the GRUB console: `sudo grub2-setpassword` (normal boots stay
password-free).

## Boot: Plymouth theme (Linux)

`plymouth/meadow/` (default; `plymouth/dusk/` and `plymouth/melange/` kept): Fedora's spinner theme, recoloured, for the
boot splash and the disk / TPM PIN prompt (`#0d1626` background, mint-bordered field and spinner,
Fedora logo at the bottom). The prompt text
stays in the system font (Noto Sans): in the initramfs Plymouth draws text only with that.
`plymouth/install.sh [meadow|dusk|melange]` (Fedora; NixOS builds it in `boot.nix`) installs it and rebuilds the initramfs; undo with
`sudo plymouth-set-default-theme -R text`.

## Login: dux-greeter (Linux)

[dux-greeter](https://github.com/duxlabs-dev/dux-shell) on greetd, themed like dux-shell (`dms-greeter sync`
copies the dux-shell theme and wallpaper). It offers Niri and dwm. It starts every session as
Wayland, so dwm goes through `suckless/session/dwm-session` (`startx` + `~/.xinitrc`, log in
`~/.local/state/dwm-session.log`) and `dwm.desktop`, both installed to `/usr/local` by `rebuild-suckless`.

```sh
sudo dnf install dux-greeter && rebuild-suckless
dms-greeter enable && dms-greeter sync         # re-run sync after changing the dux-shell theme
sudo systemctl set-default graphical.target    # greetd starts at boot
```

After every `dms-greeter enable` / `sync`, check `ls -Z /etc/greetd/config.toml` shows `xdm_etc_t`
and `root root`. Once it came out as a user-owned temp file (`initrc_tmp_t`), SELinux blocked
greetd and tty1 stayed black. Fix:
`sudo chown root:root /etc/greetd/config.toml && sudo chmod 644 /etc/greetd/config.toml && sudo restorecon -v /etc/greetd/config.toml`.

Back to the tty login: `dms-greeter uninstall && sudo systemctl set-default multi-user.target`.
A text login stays on `Ctrl+Alt+F2` either way.

## Displays: dock and clamshell (Linux)

Docked, the LG ultrawide sits **above** the laptop panel, which is centred below it. Lid closed
(clamshell) leaves only the LG; undocked, only the laptop. While docked, logind ignores the lid
(`HandleLidSwitchDocked=ignore`, Fedora's default), so closing it doesn't suspend.

- **logind**: `systemd/90-dell-dock-lid.rules` + `dock-lid-inhibit.service` hold a
  `handle-lid-switch` lock only while the Dell WD25TB4 dock (USB `413c:b0a2`) is connected. logind
  counts the laptop as docked only while the external display is *enabled*; at login the greeter's
  compositor exits, the LG is briefly not driven, and with the lid closed it suspended right after
  the password. Without the dock the lid suspends as usual, on battery or charger. Install:
  `sudo install -m644 ~/dotfiles/systemd/90-dell-dock-lid.rules /etc/udev/rules.d/ && sudo install -m644 ~/dotfiles/systemd/dock-lid-inhibit.service /etc/systemd/system/ && sudo systemctl daemon-reload && sudo udevadm control --reload && sudo udevadm trigger --action=add --attr-match=idVendor=413c --attr-match=idProduct=b0a2`
- **Niri**: `output` blocks in `niri/.config/niri/config.kdl` (the LG matched by make/model/serial,
  since the dock's connector name can change). Niri turns the panel off with the lid by itself.
- **dwm**: `display-setup` runs from `.xinitrc`; `display-watch` re-runs it on plug/unplug and lid
  open/close. `display-setup left|right|above` moves the monitor (remembered), and
  `DRY_RUN=1 display-setup` prints the `xrandr` command without running it.

## Keychron (Linux)

`udev/60-keychron-hid.rules`: lets the logged-in user open Keychron raw HID devices, so
Keychron Launcher / VIA work in Brave over WebHID (install command in the file). File dialogs
(Launcher's Export, any Save/Open) come from the GTK portal: `niri/.config/xdg-desktop-portal/`.
The GNOME portal would hand them to Nautilus, which isn't installed.

Keymap (`keychron/`): `v10-max-universal.json` is generated from my original export by
`make-universal.py`, which documents every key. The Mac/Win switch selects layers 0+1 or 2+3;
both now do the same jobs in the same places (Ctrl | Opt/Alt | Cmd/Super, Caps = Ctrl/Esc,
right space = Right Option/AltGr for Polish, Fn layer with H/J/K/L arrows, macro column
M1 screenshot, M2 lock, M3 launcher, M4 overview). Linux → switch on **Win**, macOS → **Mac**.
Import in Keychron Launcher (keep `v10-max-original.json` to go back).

## Windows 11 VM (Linux)

`win11-create` (`vm` package) defines and starts the VM with one `virt-install` command (q35, UEFI Secure
Boot, TPM 2.0, 16 GB, 6 vCPUs, 120 GB virtio disk in the no-CoW `/var/lib/libvirt/images`
subvolume, virtio network/video, SPICE). `--dry-run` prints the XML. ISOs go in that folder as
`Windows11.iso` and `virtio-win.iso`. In Setup: **Load driver** → virtio CD → `viostor\w11\amd64`
(disk) and `NetKVM\w11\amd64` (network); afterwards run `virtio-win-guest-tools.exe`.
Daily use: **`win11`** (or **Super+Alt+W** in Niri and dwm) starts the VM if it's off, waits for
Remote Desktop and connects with FreeRDP (dynamic resolution, clipboard, sound, `~` as a drive).
Password: `secret-set WIN11_PASSWORD` once, or type it in FreeRDP's dialog. User: `WIN11_USER`
(default `jjhal`; a Microsoft account may need its e-mail). Remote Desktop must be on in Windows.
Boot screens and updates: `virt-viewer -c qemu:///system --attach win11`.
Remove: `virsh -c qemu:///system undefine win11 --nvram --tpm --remove-all-storage`.

With Docker on the same machine, VMs get an address but no internet: Docker sets the
`FORWARD` policy to `DROP`, which also drops libvirt's NAT traffic. `docker/daemon.json`
(`"ip-forward-no-drop": true`, Docker ≥ 28) stops that; firewalld still filters forwarding:
`sudo install -m644 ~/dotfiles/docker/daemon.json /etc/docker/ && sudo systemctl restart docker && sudo iptables -P FORWARD ACCEPT`.

## Services trimmed (Linux)

Off or on demand, to keep the base small (all reversible with the opposite `systemctl` command):

- **Docker** starts on the first `docker` command (`docker.socket`), not at boot.
- **ModemManager** off: no WWAN modem in this laptop.
- **libvirtd** off: the modular daemons (`virtqemud`, `virtnetworkd`, …, with `virtproxyd` on the
  old socket path) already do its job.
- **sshd** off and `ssh` removed from firewalld's `public` zone: nobody logs in here over SSH.

```sh
sudo systemctl disable --now docker.service containerd.service && sudo systemctl enable --now docker.socket
sudo systemctl disable --now ModemManager.service
sudo systemctl disable --now libvirtd.service libvirtd.socket libvirtd-ro.socket libvirtd-admin.socket
sudo systemctl disable --now sshd.service && sudo firewall-cmd --permanent --zone=public --remove-service=ssh && sudo firewall-cmd --reload
```

## Niri + dux-shell (Linux)

A Wayland session next to dwm, picked in [dux-greeter](#login-dux-greeter-linux). dux-shell (bar,
launcher, notifications, lock screen) starts with it as the `dms` user service, which Fedora
installs disabled: `install.sh` runs `dms systemd enable --compositor niri` (and `mango`), which ties
it to those sessions only, not to Umbriel. Without it Niri comes
up bare (no bar, and none of the `dms/*.kdl` binds/layout/outputs below exist).

Fedora 45 runs **kmscon** instead of agetty on the VTs. kmscon keeps the display itself, so
`niri-session` typed on a kmscon VT doesn't start properly: use the greeter (greetd already
`Conflicts=kmsconvt@tty1`). For a tty-only fallback, give one VT a plain getty back:
`sudo systemctl mask kmsconvt@tty1 && sudo ln -sf /usr/lib/systemd/system/getty@.service /etc/systemd/system/autovt@tty1.service`,
log in there and run `niri-session -l`.

- `config.kdl`: Polish layout, key repeat 300/40 like dwm, then dux-shell's `dms/*.kdl` includes.
- `personal.kdl`, included last so its binds win: `Super+P` launcher, `Super+Shift+Return`
  terminal, `Super+/` key list, `Super+Shift+E` pcmanfm, `Super+Shift+Q` log out, `Super+Shift+C` close window (dwm habits;
  the colour picker moved to `Super+Alt+C`).
  Everything else is dux-shell's stock set: `Super+Shift+/` shows it.

dux-shell's settings are machine-local. `dms-theme [meadow|dusk|melange]` (run by `install.sh`, safe to
re-run) points it at the theme and its wallpaper, stops its Ghostty template (Ghostty has its own
meadow, dusk and melange themes, and that
file would land in this repo), and locks like dwm does (10 min idle, screen off 30 s after locking,
lock before suspend). It stops `dms` around the edit, since dux-shell rewrites `settings.json`
while it runs. Then `dms-greeter sync` so the login screen matches.

## Trial sessions: Mango and Umbriel (Linux)

Two more sessions in dux-greeter, to try next to Niri. Both from [Terra](https://terra.fyralabs.com),
which `install.sh` adds limited to `mangowm`, `umbriel-nightly` and Umbriel's portal (Terra also
ships matugen and ghostty, which come from the dux COPRs). Whichever isn't kept: delete its stow
package(s), its lines in `install.sh` / `packages-fedora.txt`, and this section.

- **Mango** ([mangowm](https://mangowm.github.io)): dwl-based, dwm-style tags and layouts, with
  dux-shell (`dms.service` starts with `mango-session.target`). `config.conf` sets the Polish
  layout and key repeat, then sources dux-shell's `dms/*.conf` (binds, dusk colours, layout),
  which `install.sh` deploys. Mango treats a key bound twice as a conflict instead of letting the
  later one win, so the dwm keys (`Super+P` launcher, `Super+Shift+Return` terminal,
  `Super+Shift+C` close, `Super+Shift+Q` log out, `Super+Shift+E` files, `Super+/` key list,
  `Super+Alt+W` win11) go into `dms/binds.conf` through `mango-dwm-binds` (`dms keybinds set`).
  Moved to make room: colour picker `Super+Alt+C`, split direction `Super+Alt+Return`; power menu
  stays on `Super+X`. Check after editing: `cd ~/.config/mango && mango -p`.
- **Umbriel** (`umbriel-nightly`, work in progress) with the **Noctalia** shell (Fedora's `noctalia`),
  started by `autostart` in its config. `config.toml` is the packaged example with
  `dotfiles:`-marked changes: Polish layout, key repeat, ghostty, the same dwm keys (window pinning
  moved to `Super+Alt+P`; tapping `Super` alone also opens the launcher). Check: `umbriel config validate`.
  Noctalia is set to `palettes/Dusk.json` (built from the dux-shell and Ghostty dusk themes)
  by `theme.toml`; `noctalia config validate`. Its GUI changes go to `~/.local/state/noctalia/`.

## tmux

Prefix is **Ctrl+Space** (press it twice to send Ctrl+Space to the app, e.g. completion in Neovim).

| Keys | |
|---|---|
| `ts` / `ta` (shell) | project picker / attach to `main` |
| `prefix f` | project picker (fzf over `TMUX_SESSIONIZER_DIRS` + zoxide) → session |
| `prefix s` / `S` / `X` | list sessions / new session / kill session |
| `prefix \|` / `-` / `c` | split right / split down / new window (in current dir) |
| `Ctrl+h/j/k/l` | move between panes **and** Neovim splits |
| `prefix Ctrl+l` / `Ctrl+k` | clear screen / kill line (the keys navigation took) |
| `prefix H/J/K/L` | resize (repeatable) |
| `prefix [` then `v` … `y` | copy mode, select, copy to clipboard |
| `prefix z` / `d` / `r` | zoom pane / detach / reload config |

Each pane gets its own kubeconfig copy (see the zsh README), so `kc`/`kn` in one pane never
switches the cluster in another.

## Day to day

```sh
cd ~/dotfiles && git pull && stow --restow zsh direnv nvim ghostty git tmux k9s gowall  # new files
cat ~/dotfiles/Brewfile ~/dotfiles/Brewfile.work | brew bundle --file=-                 # update (pick profile)
cat ~/dotfiles/Brewfile ~/dotfiles/Brewfile.work | brew bundle cleanup --file=-         # list unlisted packages
~/dotfiles/macos/defaults.sh                                                            # re-apply macOS defaults
zplugin-update                                                                          # zsh plugins
```

Neovim plugins: `:lua vim.pack.update()` — the lockfile `nvim-pack-lock.json` is committed.
