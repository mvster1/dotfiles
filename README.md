# Alpine dotfiles

My whole laptop setup: Alpine Linux with bspwm, next to Windows. One script takes a
fresh base Alpine to exactly this state: packages, services, system settings, desktop
and scripts.

Made for one machine, a **Lenovo IdeaPad Slim 3 15IRH10 (83NS)** with an i7-13620H.
On anything else, read the scripts before running them.

Paths starting with `~` are on the laptop; the same files are in [`home/`](home), [`etc/`](etc)
and [`usr/`](usr) here.

[Settings](#settings) · [Keys](#keys) · [Desktop](#desktop) · [Look](#look) · [Menus and tools](#menus-and-tools) ·
[Locking](#locking) · [Configuration](#configuration) · [Reinstalling](#reinstalling-from-zero) ·
[Saving changes](#saving-changes)

## Settings

[`~/settings`](home/settings) holds the things meant to be changed, one `name=value` per line:
dimming, wallpapers, cursors, borders, gaps, desktops, terminal and launcher fonts, bar, screen-off
time, battery warnings, clipboard size, screenshot folder, TV timeouts, keyboard, programs and
Firefox speeds.

Saving the file in neovim applies it, as does **Settings** in the launcher (on closing). After
another editor, run `~/vault/scripts/settings apply`. A wrong value or unknown name is reported and
nothing changes. Battery, clipboard and TV values are read when used; Firefox needs a restart.

**A value here replaces the same line in a program's own config**, so change it here.
[`settings`](home/vault/scripts/settings) has the defaults and the code that applies them.

## Starting up

1. Log in on the console and type `x`. There is no login screen.
2. [`~/.xinitrc`](home/.xinitrc) starts the sound server (PipeWire) and bspwm.
3. [`~/.config/bspwm/bspwmrc`](home/.config/bspwm/bspwmrc) sets the keyboard, desktops,
   borders and wallpaper, then starts the helpers:

| Helper | Job |
|---|---|
| `sxhkd` | keyboard shortcuts |
| `desktop-watch` | keeps desktops in order |
| `battery-warning` | checks the battery every 60 seconds |
| `clipboard watch` | remembers what you copy |
| `theme-toggle apply` | applies light or dark |
| `picom` | dims unfocused windows (unless disabled) |

The bar stays off until `alt + b`.

## Keys

Set in [`~/.config/sxhkd/sxhkdrc`](home/.config/sxhkd/sxhkdrc). Reload with `ctrl + alt + Escape`.

| Keys | Action |
|---|---|
| `ctrl + alt + t` | terminal |
| `alt + e` | launcher |
| `super + e` | file manager |
| `super + v` | clipboard history |
| `super + shift + v` | paste a copied image as a file |
| `alt + '` | screenshot |
| `alt + b` | show or hide the bar |
| `super + shift + x` | lock |
| `alt + q` / `super + alt + k` | close / kill window |
| `alt + tab` | last window; keep `alt` held for more (`shift`: backwards) |
| `alt + j` / `alt + k` | previous / next desktop |
| `super + 1…9, 0` | desktop 1 to 10 |
| `alt + shift + j` / `k` | send window to previous / next desktop |
| `alt + t` / `shift + t` / `s` / `f` | tiled / pseudo tiled / floating / fullscreen |
| `alt + z` | one window at a time, on or off |
| `alt + u` | swap with the next window |
| `ctrl + alt + h/j/k/l` | move window beside its neighbor |
| `super + h/j/k/l` | move floating window (with `shift`: resize) |
| `alt + F1` / `F2` / `F3` / `F4` | mute / volume down / volume up / mic mute |
| `alt + F5` / `F6` | brightness down / up |
| `ctrl + alt + r` / `q` | restart / quit bspwm |

The media keys work too.

## Desktop

**Windows** (`bspwmrc`): tiled, 1 px border, no gaps. `feh` opens floating and centered.

**Desktops stay in order** ([`desktop-watch`](home/.config/bspwm/desktop-watch)): close the last
window of desktop 2 and desktop 3 becomes 2, 4 becomes 3. Moving a window away does not do this.
A desktop in one-window mode goes back to tiled when one window is left.

**Dimming** ([`~/.config/picom/picom.conf`](home/.config/picom/picom.conf)): unfocused windows are
darker, by a separate amount for light and dark mode. Rofi is never dimmed. The amounts are `dim_light` and
`dim_dark` in [Settings](#settings).
Turn picom off in the launcher to save memory.

**Bar** ([`~/vault/scripts/bar`](home/vault/scripts/bar), settings at the top): desktops (click to
switch), CPU, memory, temperatures, disk, Wi-Fi, Bluetooth, volume, mic, brightness, battery,
date. It hides over fullscreen windows.

## Look

[`theme-toggle`](home/vault/scripts/theme-toggle) switches light and dark (default dark), from the
launcher. It changes GTK apps, terminal, rofi, bar, borders, dimming, wallpaper, cursor, Neovim, glow and
Claude Code. Wallpapers, cursors, borders and dimming come from
[Settings](#settings); other colors are in the script, and the files it generates are overwritten.

| What | Where |
|---|---|
| Theme | adw-gtk3, Faenza icons |
| Wallpaper | `~/vault/wallpapers/sunbather-wallpaper-{light,dark}.png` |
| Cursor | Capitaine; pick another with **Cursor theme** in the launcher |
| Fonts | Hack; SF Pro Text for serif ([`fonts.conf`](home/.config/fontconfig/fonts.conf)) |
| Launcher style | [`~/.config/rofi/config.rasi`](home/.config/rofi/config.rasi) |

## Menus and tools

Scripts are in [`~/vault/scripts`](home/vault/scripts). Menus open from the launcher (`alt + e`).

| Name | What it does |
|---|---|
| **Wi-Fi** | connect to or forget networks (no enterprise logins) |
| **Bluetooth** | pair and connect. Turns Bluetooth on, and off again on closing if nothing is connected. In a terminal: `bt`, `btoff` (needed for devices that ask for a code) |
| **USB drives** | open and eject; drives mount in `/media` ([`usb-mount`](usr/local/sbin/usb-mount)) |
| **Power menu** | power mode and battery conservation |
| **TV menu** | starts the TV panel (this PC) or the phone server. They stop a few minutes after the page is closed |
| **Cursor theme** | change the mouse cursor |
| **Toggle light/dark mode** | see [Look](#look) |
| **Disable/Enable picom** | compositor on or off, remembered |
| **Spotify** | spotatui |
| **Webcam** | mirrored preview |
| **Markdown preview** | `mdview file.md`, or pick a file. Separate private repository, see [By hand](#4-by-hand) |
| `soql <org alias>` | SOQL shell for a Salesforce org, in a terminal. Enter runs, `\\` continues the line, `.save file.csv` saves the result, `.help` lists the rest ([`soql`](home/.local/bin/soql)) |
| Screenshot (`alt + '`) | Flameshot, saved to `~/vault/screenshots`. It closes when done, so pinning to screen does not work ([`flameshot.ini`](home/.config/flameshot/flameshot.ini)) |
| Clipboard (`super + v`) | last 50 texts and images. `Enter` pastes, `alt + delete` removes. Forgotten at the next login |

Launcher entries are in [`~/.local/share/applications`](home/.local/share/applications).

## Locking

`super + shift + x`, closing the lid, or the power button (the last two also suspend). Open rofi
menus and screenshots are closed first. A menu left open inside an app can still stop the lock.
An idle screen turns off after 10 minutes **without locking**.

The setup assumes **one X session**; `x` refuses to start a second one.

## Configuration

One entry per program or part of the system: the file, then what is set in it.

### bspwm

[`~/.config/bspwm/bspwmrc`](home/.config/bspwm/bspwmrc)

- Keyboard, desktops on `eDP-1`, border, gaps and split ratio come from [Settings](#settings)
- No border or gap in one-window mode
- `feh` floating and centered
- Starts the helpers once, at login

### sxhkd

[`~/.config/sxhkd/sxhkdrc`](home/.config/sxhkd/sxhkdrc)

- Every shortcut in [Keys](#keys), and the media keys (volume in steps of 5%)

### picom

[`~/.config/picom/picom.conf`](home/.config/picom/picom.conf)

- `glx` backend, vsync, redraws only what changed
- Steps aside for fullscreen windows
- Dimming: `theme-toggle` writes `inactive-dim` from [Settings](#settings)
- Rofi is excluded (`focus-exclude`)

### alacritty

[`~/.config/alacritty/alacritty.toml`](home/.config/alacritty/alacritty.toml)

- Font size 7.1, 10 px padding, blinking beam cursor, 1 line per scroll step
- `shift + enter` inserts a new line
- Colors come from `theme.toml`, written by `theme-toggle`

### rofi

[`~/.config/rofi/config.rasi`](home/.config/rofi/config.rasi)

- `android_notification` theme, Hack 12
- Colors of both modes come from `colors.rasi`, written by `theme-toggle`

### zsh

[`~/.zshrc`](home/.zshrc)

- oh-my-zsh, `bira` theme, `git` plugin; 5000 lines of history, shared between terminals
- `x`, `startx`: start the desktop only if it is not running
- `bt`, `btoff`: Bluetooth on and off
- `v`, `vi`, `vim` (neovim), `py`, `spotify`, `copy`, `cppath`, `claude`, `uptime`
- `archdesk` (SSH to the desktop PC), `getcover` (a local Python project)

### Login and session

[`~/.xinitrc`](home/.xinitrc)

- Sound: PipeWire, WirePlumber and pipewire-pulse, started with the desktop and stopped with it
- Temporary files and cache in `/tmp`, which is kept in RAM
- [`.profile`](home/.profile) sets the same folders for console logins

### neovim

[`~/.config/nvim/init.vim`](home/.config/nvim/init.vim)

- Plugins (vim-plug): `auto-pairs`, `nvim-lspconfig`
- Line numbers, 4-space indent, suggestions while typing
- Python: `ty` and `ruff`, format on save
- Terminal background; follows light and dark while open

### pcmanfm

[`~/.config/pcmanfm/default/pcmanfm.conf`](home/.config/pcmanfm/default/pcmanfm.conf)

- Icon view, sorted by name, hidden files off
- Removable drives mount automatically while it is open
- [`libfm.conf`](home/.config/libfm/libfm.conf): double click to open, delete to trash with confirmation, `xarchiver` for archives

### feh

[`~/.config/feh/themes`](home/.config/feh/themes)

- 700×700 window, large images shrunk to fit, dark background
- Opening one image lets the arrows go through its folder ([`view-image`](home/vault/scripts/view-image))

### mpv

[`~/.config/mpv/mpv.conf`](home/.config/mpv/mpv.conf)

- Hardware video decoding

### Flameshot

[`~/.config/flameshot/flameshot.ini`](home/.config/flameshot/flameshot.ini)

- Always saves to `~/vault/screenshots`, white interface, legacy X11 capture

### Mousepad and GTK file dialogs

[`~/.config/glib-2.0/settings/keyfile`](home/.config/glib-2.0/settings/keyfile)

- Mousepad: Monospace 14, word wrap, restores the last session

### Firefox

[`firefox/user.js`](firefox/user.js)

- No animations, smooth scrolling, set scroll and touchpad speed
- Copied into the profile by hand (see [Reinstalling](#reinstalling-from-zero))

### Fonts

[`~/.config/fontconfig/fonts.conf`](home/.config/fontconfig/fonts.conf)

- Hack for monospace, sans-serif and system fonts; SF Pro Text for serif
- Nerd Font symbols and Noto for missing characters and emoji

### Default apps and folders

[`~/.config/mimeapps.list`](home/.config/mimeapps.list)

- Images: feh. Text and code: mousepad. Web: Firefox ESR
- [`user-dirs.dirs`](home/.config/user-dirs.dirs): Downloads, Documents, Pictures and the rest live in `~/vault`

### GTK theme

[`~/.config/xsettingsd/xsettingsd.conf`](home/.config/xsettingsd/xsettingsd.conf)

- Theme and icons, written by `theme-toggle`

### Lid and buttons

[`/etc/acpi/handler.sh`](etc/acpi/handler.sh)

- Lid close, power and sleep buttons: close rofi and Flameshot, lock, suspend
- Also suspends if unplugged with the lid closed

### Power and battery

[`/etc/tlp.d/10-laptop.conf`](etc/tlp.d/10-laptop.conf)

- Balanced on battery, performance plugged in
- Conservation (limited charge) is `STOP_CHARGE_THRESH_BAT0=1`; the power menu changes it through [`conservation`](usr/local/sbin/conservation)

### Root access

[`/etc/doas.d/`](etc/doas.d)

- Group `wheel` uses `doas`, password remembered for a while
- No password for the exact commands of the Bluetooth, power and USB menus

### Network

[`/etc/network/interfaces`](etc/network/interfaces)

- DHCP on `wlan0`; Wi-Fi by `wpa_supplicant` ([`conf.d`](etc/conf.d/wpa_supplicant))
- DNS fixed to Cloudflare in [`resolv.conf`](etc/resolv.conf); [`udhcpc.conf`](etc/udhcpc/udhcpc.conf) keeps it
- Hostname in [`hostname`](etc/hostname) and [`hosts`](etc/hosts)

### Touchpad

[`/etc/X11/xorg.conf.d/40-libinput.conf`](etc/X11/xorg.conf.d/40-libinput.conf)

- Tap to click, two-finger tap is right click, natural scrolling

### Swap

[`/etc/conf.d/zram-init`](etc/conf.d/zram-init)

- 4 GB, zstd, in RAM

### Boot, graphics, console

[`/etc/default/grub`](etc/default/grub)

- 5-second menu that also finds Windows
- [`intel-gpu.conf`](etc/modprobe.d/intel-gpu.conf): blocks `xe`, so `i915` is used
- [`loadkmap`](etc/conf.d/loadkmap): ABNT2 keyboard on the console
- [`acpid`](etc/conf.d/acpid): restarted if it stops

### Packages and services

[`packages.txt`](packages.txt)

- Everything installed; [`services.txt`](services.txt) lists what starts at boot (not Bluetooth)

## Reinstalling from zero

**Back up first.** Step 2 erases the Alpine partition, including everything in the home
folder. Windows and its files are not touched.

### 1. Start the live USB

Boot the Alpine USB, log in as `root` and run `setup-alpine`. Answer:

| Question | Answer |
|---|---|
| Keyboard | `br`, then `br` |
| Hostname | `idealpine` |
| Network | `wlan0`, pick the Wi-Fi network, `dhcp` |
| Timezone | `America/Sao_Paulo` |
| User | `f9c6d9` (the script expects this name) |
| SSH server | `none` |
| **Disk** | **`none`**, so it doesn't erase the whole disk |
| Configs and cache | `none` |

Keep the defaults for anything else.

### 2. Install the base system on the Alpine partition

Check the partitions first:

```sh
apk add e2fsprogs dosfstools
blkid
```

The Alpine partition must show `LABEL="alpine"` (normally `/dev/nvme0n1p5`), and
`/dev/nvme0n1p1` must be `TYPE="vfat"`: that is the EFI partition, shared with Windows.
**Never format `nvme0n1p1` to `nvme0n1p4`.** If this doesn't match, stop here.

```sh
root=$(findfs LABEL=alpine) && echo "$root"
```

If that printed the Alpine partition, erase it and install:

```sh
mkfs.ext4 -L alpine "$root"
modprobe ext4
mount -t ext4 "$root" /mnt
mkdir -p /mnt/boot/efi
mount -t vfat /dev/nvme0n1p1 /mnt/boot/efi
setup-disk -m sys -B grub /mnt
reboot
```

If the laptop starts Windows instead of the boot menu, pick "Alpine Linux" in the
laptop's own boot menu.

### 3. Run the script

Log in as `f9c6d9`, with internet working:

```sh
doas apk add git
git clone https://github.com/mvster1/dotfiles.git ~/vault/dotfiles
doas sh ~/vault/dotfiles/install.sh
doas reboot
```

It makes the system match this repository: **packages and services not listed here are removed or
disabled**. It ends with a list of anything that needs attention. It can be run again safely, and
saves the files it replaces in `/root/dotfiles-backup-<date>`.

### 4. By hand

Log in and type `x` to start the desktop. Then:

- `gh auth login`, for GitHub
- so git can commit in this repository:
  ```sh
  cd ~/vault/dotfiles
  git config user.name mvster1
  git config user.email 146800336+mvster1@users.noreply.github.com
  ```
- Claude Code: `curl -fsSL https://claude.ai/install.sh | bash`
  - ClickUp in Claude Code: `claude mcp add --transport http --scope user clickup https://mcp.clickup.com/mcp`,
    then `/mcp` inside it to sign in
- Salesforce orgs for `sf` and `soql`: `sf org login web --alias <alias>`
- IP addresses are not stored here: put them back where `~/.zshrc` and `~/.local/bin/tailscale-menu`
  say `LAN_IP` and `TAILSCALE_IP`
- Firefox: add-ons, bookmarks and logins. For its settings (no animations, slower scrolling), open it once, close it and run
  `cp ~/vault/dotfiles/firefox/user.js ~/.config/mozilla/firefox/*.default-release/`
- `spotatui`, to log in to Spotify
- SF Pro Text: put the font files in `~/.local/share/fonts/sf-pro` and run `fc-cache`. Apple's license does not
  allow sharing them here; without them Hack is used
- **TV panel**: it is in a separate private repository. Clone it to `~/vault/tv-control`, run
  `ln -s ~/vault/tv-control/tv ~/.local/bin/tv` and restore `~/.ssh/tv` and `~/.ssh/config`
- **Markdown preview**: also a separate private repository. Clone `mvster1/mdview` to `~/vault/projects/mdview` and run
  `ln -s ~/vault/projects/mdview/mdview ~/.local/bin/mdview`
- **Bluetooth** in the launcher, to pair devices (`bt` for the ones that ask for a code)
- Nicotine+: log in and choose the folders to share
- restore personal files from a backup

Passwords, keys, saved Wi-Fi networks and browser data are not in this repository.

## Saving changes

```sh
cd ~/vault/dotfiles
./update.sh
git diff
git add -A && git commit -m "Update" && git push
```

To track a new file, copy it once into `home/` or `etc/` at the same path. The doas rules are
not updated by the script, so edit those here by hand.
| Path | Contents |
|---|---|
| `install.sh` | sets everything up |
| `update.sh` | copies the laptop's current state here |
| `home/`, `etc/`, `usr/` | copied to the home folder, `/etc`, `/usr/local` |
| `cursors/` | white [Capitaine cursor](https://github.com/keeferrourke/capitaine-cursors) (LGPL-3.0) |
| `firefox/` | Firefox settings |
| [`WIKI.md`](WIKI.md) | code map for whoever edits it; update it with every change |

This repository is public: check `git diff` for anything private before uploading.
