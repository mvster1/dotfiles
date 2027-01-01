# Wiki

Map of this repository, written so that an LLM (or a person) can work on it without reading all
the code. Read this first, open only the files you need, and update this page with every change.

## Basics

- One machine: Lenovo IdeaPad Slim 3 15IRH10, Alpine Linux, dual boot with Windows.
- User `f9c6d9` (hardcoded in `install.sh`, doas rules, `.desktop` files, `etc/acpi/handler.sh`).
- X11 with bspwm. No display manager: log in on a console and type `x` (runs `exec startx`). `x` and `startx` are `.zshrc` functions that refuse
  if X is already running; calling `/usr/bin/startx` or using another shell skips the check.
- Init is OpenRC, root access is `doas`, shell is zsh. `/bin/sh` scripts run under BusyBox
  (for example `pgrep` has no `-c`, `mktemp` needs six `X`).
- **The laptop is the source of truth.** The repository is a copy of it, refreshed with `update.sh`.
- The repository is public: never add passwords, keys, network names or personal paths.
- **One X session at a time is assumed.** See "Limits".

## Layout

| Path | Installed to | Contents |
|---|---|---|
| `install.sh` | | fresh Alpine to this setup, run as root, safe to repeat |
| `update.sh` | | laptop to repository, run as the user |
| `packages.txt` | | `/etc/apk/world` plus `python3`; `@testing` marks edge/testing |
| `services.txt` | | `<runlevel> <service>` per line |
| `home/` | `$HOME` | configs, `.desktop` entries, scripts, wallpapers |
| `etc/` | `/etc` | system settings |
| `usr/local/sbin/` | same | root helpers |
| `cursors/` | `~/.local/share/icons` | white Capitaine cursor tarball |
| `firefox/user.js` | copied by hand | Firefox preferences |
| `README.md` | | full documentation, for people |

## install.sh and update.sh

`install.sh`, in order: enables the community and `@testing` repositories, installs
`packages.txt` and **removes any package not listed**; creates the user and groups; copies `etc/`
and the helpers (replaced files go to `/root/dotfiles-backup-<date>`); adds tmpfs `/tmp`; keeps
saved Wi-Fi networks; enables the services in `services.txt` and **disables the others**; copies
`home/`; installs the cursor, oh-my-zsh, Neovim plugins, `ty` (venv) and `spotatui` (built with
cargo, version pinned in the script) and the Salesforce CLI (npm, version pinned too, prefix
`~/.local` from `home/.npmrc`); runs `update-grub`.

`update.sh`:
- refreshes files already in `home/`, `etc/`, `usr/`
- adds new files from `~/vault/scripts` (all), `~/.local/bin` (scripts only, not programs or
  links), `~/.local/share/applications` (not the generated entries) and the two wallpapers set by
  `theme-toggle`; a new file elsewhere must be copied in by hand once
- skips files rewritten by `theme-toggle` and `cursor-menu`, and `etc/doas.d/*` (root only)
- resets battery conservation to on, and removes open document paths from the Mousepad state
- replaces home (`192.168.x`) and Tailscale addresses with `LAN_IP` and `TAILSCALE_IP`
- does not commit

## Session startup

1. `.xinitrc`: sets `XDG_*`, runtime dir `/tmp/runtime-<uid>`, cache in `/tmp`; under
   `dbus-run-session` starts pipewire, wireplumber and pipewire-pulse if not running, runs
   `bspwm`, then stops the audio programs it started.
2. `bspwmrc` (every start and `bspc wm -r`): wallpaper
   (`theme-toggle wallpaper`), ABNT2 keyboard, 10 desktops on `eDP-1`,
   border 1, gap 0, border colors (`theme-toggle borders`), floating centered rule for feh,
   `picom-toggle apply`.
3. Only at login (`$1` is 0): sxhkd, `desktop-watch`, `theme-toggle apply`,
   battery-warning, `clipboard watch`. The bar is not started: `alt + b` shows it.

`~/.config/bspwm/desktop-watch` keeps the desktops in sequence (when the last window of one is
closed, the windows of the later desktops move back) and returns a monocle desktop to tiled when
one window or none is left.

`.profile` and `.zshrc` set the same XDG variables for console shells.

## Settings (`home/settings`, installed in `~/settings`)

`vault/scripts/settings` owns the names, types and defaults (`table()`), validates, and applies.
Scripts read values with `settings get NAME`. `apply` rewrites lines in `alacritty.toml`,
`rofi/config.rasi`, `flameshot.ini` and Firefox `user.js`, then runs `theme-toggle apply` and
restarts the bar. `bspwmrc` runs `settings login`. A new setting needs `table()`, the file and the
code that uses it.

## Scripts (`home/vault/scripts`, installed in `~/vault/scripts`)

| Script | What it does | Run by | State and helpers |
|---|---|---|---|
| `alt-tab` | most recently used window switching on the current desktop; `back` reverses; watches for left Alt release | sxhkd | `$XDG_RUNTIME_DIR/alt-tab$DISPLAY` and `.lock` |
| `bar` | lemonbar: desktops (current and occupied), CPU, memory, temperatures, disk, Wi-Fi, Bluetooth, brightness, volume, mic, battery, TLP mode, conservation, date (weekday in Portuguese). Hides over fullscreen windows. Stops older copies and any lemonbar first | `alt + b`, theme-toggle | bitmap font only |
| `battery-warning` | rofi warning at 10% and 5% | bspwmrc | |
| `bluetooth-menu` | connect, pair, forget; starts the service and stops it on close if nothing is connected | rofi | `doas rc-service bluetooth start/stop` |
| `clipboard` (Python) | text and image history (50 entries), paste with rofi; `watch`, `clear` | bspwmrc, `super + v` | `$XDG_RUNTIME_DIR/clipboard`, cleared when the watcher starts |
| `cursor-menu` (Python) | pick a cursor theme and apply it to running programs; `status`, `NAME` | rofi, theme-toggle | `~/.local/share/icons/default/index.theme` |
| `picom-toggle` | `on`, `off`, `apply`, `status`, no argument toggles | rofi, bspwmrc | `$XDG_STATE_HOME/picom-mode` (default on); writes `picom-toggle.desktop` |
| `power-menu` | TLP mode and battery conservation | rofi | `doas tlp`, `doas conservation` |
| `theme-toggle` | light/dark (default dark); `light`, `dark`, `apply`, `status`, `borders`, `wallpaper` | rofi, bspwmrc | `$XDG_STATE_HOME/theme-mode` |
| `screenshot` | runs flameshot, hands a copied image to `xclip`, then closes flameshot | `alt + '` | |
| `tv-menu` | start and stop the TV panel on this PC and the server for the phone; shows the phone link; the servers stop a few minutes after the page is closed | rofi | `~/.local/bin/tv`, token in `~/.config/tv-ui` |
| `usb-menu` | open and eject USB drives | rofi | `doas usb-mount` |
| `view-image` | feh on one image (arrows browse the folder) or on several | `feh.desktop` | |
| `wifi-menu` | scan, connect, forget, using `wpa_cli` on `wlan0`; no enterprise logins | rofi | wpa_supplicant config |

### What theme-toggle rewrites

`xsettingsd.conf` (GTK theme and icons), `alacritty/theme.toml`, `rofi/colors.rasi`, glow style,
`~/.claude/themes/desktop.json`, `theme-toggle.desktop`, `inactive-dim` in `picom.conf` (then reloads picom with SIGUSR1), the wallpaper
(`sunbather-wallpaper-light.png` or `-dark.png`), border colors (dark: white focused,
`#181818` normal; light: black focused, `#fafafa` normal, so unfocused borders do not show), then restarts the bar and switches the cursor (white in dark,
dark in light). Neovim watches the state file and follows. Edit these colors in the script, not
in the generated files.

## Keys (`home/.config/sxhkd/sxhkdrc`)

| Keys | Action |
|---|---|
| `ctrl + alt + t` | alacritty |
| `alt + e` | rofi launcher |
| `super + e` | pcmanfm |
| `super + v` | clipboard history |
| `super + shift + v` | paste a clipboard image as a file (`~/.local/bin/paste-img`, for pcmanfm) |
| `alt + '` | `screenshot`: flameshot (saves to `~/vault/screenshots`) |
| `super + shift + x` | slock |
| `alt + q` / `super + alt + k` | close / kill window |
| `alt + j` / `alt + k` | previous / next desktop |
| `super + 1…9, 0` | desktop 1 to 10 |
| `alt + shift + j` / `k` | move window to previous / next desktop |
| `alt + tab` (`shift`) | alt-tab script |
| `alt + t`, `shift + t`, `s`, `f` | tiled, pseudo tiled, floating, fullscreen |
| `alt + z` | monocle on/off (only with more than one window) |
| `alt + u` | swap with next window |
| `ctrl + alt + h/j/k/l` | move window next to its sibling |
| `super + h/j/k/l` (`shift`) | move floating window (resize) |
| `alt + b` | hide or show the bar |
| `alt + F1…F6`, media keys | mute, volume down, up, mic mute, brightness down, up |
| `ctrl + alt + r` / `q` | restart / quit bspwm |
| `ctrl + alt + Escape` | reload sxhkd |

## Terminal tools (`home/.local/bin`)

`soql <org alias>`: Python REPL over `sf data query --json`, read-only. Tables print to the terminal;
BusyBox `less -S` only for too wide or very long ones (it cannot scroll sideways). History in
`~/.soql_history`; `.save` writes CSV to the current folder.

`tailscale-menu` (launcher: Tailscale): starts and stops Tailscale, SSH into the desktop PC and the phone.
`startx`: Alpine's script, with the server auth file in `$XDG_RUNTIME_DIR`.
`~/vault/scripts/nearmint-deploy`: sends a project's `main` to the phone that hosts it.

## Launcher entries (`home/.local/share/applications`)

bluetooth-menu, cursor-menu, power-menu, spotify (spotatui in alacritty), usb-menu, wifi-menu, theme-toggle (generated),
picom-toggle (generated, not in the repository), tv-panel (shown as "TV menu", runs `tv-menu`; the panel is in a separate private
repository), webcam (ffplay, mirrored), feh and libfm-pref-apps (hidden), mdview (Markdown preview; the program is in a separate private
repository, `update.sh` skips its link).

## App configs (`home/`)

| File | Notes |
|---|---|
| `.zshrc` | oh-my-zsh `bira`; functions `x`, `startx` (start X only once); aliases `v`/`vi`/`vim` (nvim), `spotify` (spotatui), `claude`, `py`, `copy`, `archdesk` (ssh to the desktop); functions `bt`, `cppath`; `btoff` |
| `.config/nvim/init.vim` | vim-plug, auto-pairs, lspconfig, `ty` and `ruff`, format Python on save, terminal background, follows theme |
| `.config/alacritty` | font 7.1, `Shift+Enter` sends escape + return |
| `.config/picom/picom.conf` | glx, vsync, damage, unredirect fullscreen, dims unfocused windows (not rofi); `theme-toggle` sets `inactive-dim` from the `dim_light` / `dim_dark` settings |
| `.config/rofi/config.rasi` | android_notification theme, Hack 12 |
| `.config/fontconfig/fonts.conf` | Hack for monospace, sans and system-ui; SF Pro Text for serif (installed by hand) |
| `.config/mimeapps.list` | images to feh, text and code to mousepad, web to Firefox ESR |
| `.config/user-dirs.dirs` | XDG folders under `~/vault` |
| `libfm`, `pcmanfm` | xarchiver as archiver; window size is saved, so it changes often |
| `glib-2.0/settings/keyfile` | GTK file chooser and Mousepad state |
| `mpv`, `flameshot`, `feh/themes` | hardware decoding, save folder, window size |

## System (`etc/`, `usr/`)

| File | Notes |
|---|---|
| `tlp.d/10-laptop.conf` | balanced on battery, performance plugged in; `STOP_CHARGE_THRESH_BAT0` is conservation (1 on) |
| `acpi/handler.sh` | power button, sleep button and lid close lock with slock (**on display `:0`**) and suspend; also when unplugged with lid closed |
| `doas.d/` | wheel with `persist`; no password for the bluetooth, power and USB commands. Edited by hand in the repository |
| `X11/xorg.conf.d/40-libinput.conf` | tap to click, natural scrolling |
| `modprobe.d/intel-gpu.conf` | blacklists `xe`, so `i915` is used |
| `network/interfaces`, `udhcpc`, `resolv.conf` | DHCP on `wlan0`, fixed 1.1.1.1 DNS |
| `conf.d/` | zram 4 GB zstd swap, ABNT2 console keymap, acpid, wpa_supplicant |
| `default/grub` | 5 s menu, finds Windows with os-prober |
| `usr/local/sbin/conservation` | `on`/`off`, edits the TLP file and applies it |
| `usr/local/sbin/usb-mount` | `mount`/`eject`, USB drives only, mounts in `/media/<dev>` |

Bluetooth is not started at boot.

## Not in the repository, on purpose

- Rewritten on the laptop, so `update.sh` leaves the repository copy as is: `alacritty/theme.toml`,
  `rofi/colors.rasi`, `xsettingsd.conf`, `theme-toggle.desktop`, `icons/default/index.theme`,
  the conservation setting in the TLP file and Mousepad's open documents. A difference there is normal.
- Generated: `picom-toggle.desktop`, `~/.claude/themes/desktop.json`.
- May hold logins or personal data: spotatui, Nicotine+, qBittorrent, `gh`, GTK bookmarks.

## Limits

With a second X session (only possible by skipping the check in `.zshrc`): the lid lock only reaches `:0`, `bar`
kills the other session's lemonbar, only one clipboard watcher runs, and the first session owns
the sound server. This is accepted: the laptop is meant to run one session, so do not add
support for more. If the only running session is not `:0`, the lid does not lock it.
