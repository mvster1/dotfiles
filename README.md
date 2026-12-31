# Alpine dotfiles

My whole laptop setup: Alpine Linux with bspwm, next to Windows. One script takes a
fresh base Alpine to exactly this state: packages, services, system settings, desktop
and scripts.

Made for one machine, a **Lenovo IdeaPad Slim 3 15IRH10 (83NS)** with an i7-13620H.
On anything else, read the scripts before running them.

| | |
|---|---|
| Window manager | bspwm, sxhkd, picom (dims unfocused windows; can be turned off in the launcher) |
| Bar | lemonbar, hidden until `alt + b`, with CPU, memory, temperatures, disk space, Wi-Fi and Bluetooth |
| Launcher and menus | rofi |
| Terminal and shell | alacritty, zsh with oh-my-zsh |
| Editor | neovim with vim-plug; ruff and ty for Python |
| Files and images | pcmanfm (right-click to compress or extract, with xarchiver), feh |
| Text files | mousepad |
| Theme | adw-gtk3, light or dark, through xsettingsd |
| Cursor | Capitaine, white in dark mode and dark in light mode; others can be picked in the launcher |
| Fonts | Hack almost everywhere, SF Pro Text for serif text (installed by hand) |
| Clipboard | text and image history in rofi, kept in memory for the session |
| Music | spotatui (Spotify Premium), built from source by `install.sh` |
| File sharing | Nicotine+ |
| Markdown reader | glow |
| Lock | slock, with `super + shift + x`, or when the lid closes; an idle screen turns off without locking |
| Screen recording | SimpleScreenRecorder |
| Power | TLP: balanced on battery, performance when plugged in, battery conservation switchable in the power menu, shown on the bar |
| Swap | 4 GB compressed in RAM (zram), nothing on disk |
| Wi-Fi | wpa_supplicant with a rofi menu |
| Bluetooth | off at startup; a rofi menu turns it on, and off again on closing if nothing is connected. `bt` starts it and opens bluetuith, `btoff` stops it |
| USB drives | rofi menu to open and eject |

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

It ends with a list of anything that needs attention. It can be run again safely, and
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
- Firefox: add-ons, bookmarks and logins. For its settings (no animations, slower scrolling), open it once, close it and run
  `cp ~/vault/dotfiles/firefox/user.js ~/.config/mozilla/firefox/*.default-release/`
- `spotatui`, to log in to Spotify
- SF Pro Text: put the font files in `~/.local/share/fonts/sf-pro` and run `fc-cache`. Apple's license does not
  allow sharing them here; without them Hack is used
- **TV panel**: it is in a separate private repository. Clone it to `~/vault/tv-control`, run
  `ln -s ~/vault/tv-control/tv ~/.local/bin/tv` and restore `~/.ssh/tv` and `~/.ssh/config`
- **Bluetooth** in the launcher, to pair devices (`bt` for the ones that ask for a code)
- Nicotine+: log in and choose the folders to share
- restore personal files from a backup

Passwords, keys, saved Wi-Fi networks and browser data are not in this repository.

## Everyday use

| Keys | Action |
|---|---|
| `ctrl + alt + t` | terminal |
| `alt + e` | launcher, also opens **TV menu**, **Wi-Fi**, **Bluetooth**, **Spotify**, **USB drives**, **Power menu**, **Webcam**, **Cursor theme**, **Toggle light mode** (or **Toggle dark mode**) and **Disable picom** (or **Enable picom**) |
| `super + e` | file manager |
| `super + v` | clipboard history: `Enter` pastes, `alt + delete` removes |
| `super + shift + v` | paste a copied image as a file in the file manager |
| `alt + '` | screenshot |
| `alt + b` | hide or show the bar |
| `super + shift + x` | lock the screen |
| `alt + q` | close window; an emptied desktop is filled by the ones after it |
| `alt + tab` | last used window; hold `alt` and keep tapping `tab` for the others (`shift`: backwards) |
| `alt + j` / `alt + k` | previous / next desktop |
| `super + 1` to `super + 9`, `super + 0` | go to desktop 1 to 10 (or click it in the bar) |
| `alt + shift + j` / `alt + shift + k` | move window to previous / next desktop |
| `alt + t` / `alt + s` / `alt + f` | tiled / floating / fullscreen |
| `alt + z` | one window at a time, on or off |
| `ctrl + alt + r` / `ctrl + alt + q` | restart / quit bspwm |

The rest is in [`sxhkdrc`](home/.config/sxhkd/sxhkdrc).

## What is where

| Path | Contents |
|---|---|
| `install.sh` | sets everything up |
| `update.sh` | copies the laptop's current state into this repository |
| `packages.txt` | installed packages |
| `services.txt` | services and when they start |
| `home/` | copied to the home folder |
| `etc/` | copied to `/etc` |
| `cursors/` | the white [Capitaine cursor](https://github.com/keeferrourke/capitaine-cursors) (LGPL-3.0), which Alpine does not package |
| `firefox/` | Firefox settings, copied by hand |
| `WIKI.md` | map of the code, for an LLM or a person; update it with every change |
| `usr/` | the helpers that mount USB drives and switch battery conservation, copied to `/usr/local/sbin` |

## Saving changes

```sh
cd ~/vault/dotfiles
./update.sh
git diff
git add -A && git commit -m "Update" && git push
```

To track a new file, copy it once into `home/` or `etc/` at the same path. The doas rules are
not updated by the script, so edit those here by hand.
This repository is public: check `git diff` for anything private before uploading.
