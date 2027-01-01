#!/bin/sh
# install.sh: turn a fresh base Alpine into my laptop setup.
#
#   Run as root, after the base install described in README.md:
#     sh install.sh
#
# Safe to run again: it only changes what differs. It never touches partitions,
# and files it replaces are first copied to /root/dotfiles-backup-<date>.

set -eu
user=f9c6d9
timezone=America/Sao_Paulo

repo=$(cd "$(dirname "$0")" && pwd)
home=/home/$user
backup=/root/dotfiles-backup-$(date +%Y%m%d-%H%M%S)
stage=""
problems=""

say()  { printf '\n\033[1;36m==> %s\033[0m\n' "$1"; }
warn() { printf '\033[1;33mwarning: %s\033[0m\n' "$1" >&2; problems="$problems
  - $1"; }
die()  { printf '\033[1;31merror: %s\033[0m\n' "$1" >&2; exit 1; }
as_user() { su -s /bin/sh "$user" -c "$1"; }
trap '[ -z "$stage" ] || rm -rf "$stage"' EXIT

# put <file> <target>: copy a file, saving the old one if it is different
put() {
	cmp -s "$1" "$2" && return 0
	if [ -e "$2" ]; then
		mkdir -p "$backup$(dirname "$2")"
		cp -p "$2" "$backup$2"
	fi
	mkdir -p "$(dirname "$2")"
	cp "$1" "$2"
}

# --- checks
[ "$(id -u)" = 0 ] || die "run this as root: doas sh install.sh"
[ -f /etc/alpine-release ] || die "this is not Alpine"
[ "$(awk '$2 == "/" { t = $3 } END { print t }' /proc/mounts)" != tmpfs ] ||
	die "this is the live USB. Install base Alpine first (see README.md)"
[ -s "$repo/packages.txt" ] || die "packages.txt is missing, clone the whole repository"

say "Packages"
repos=/etc/apk/repositories
if ! grep -q '^[^#].*/community' $repos; then
	main=$(grep -m1 '^http.*/main' $repos) || die "no online repository in $repos"
	echo "${main%/main}/community" >> $repos
fi
# only for packages marked @testing in packages.txt; nothing else comes from there
grep -q '^@testing ' $repos ||
	echo "@testing http://dl-cdn.alpinelinux.org/alpine/edge/testing" >> $repos
apk update || die "no internet connection"
# shellcheck disable=SC2046
if ! apk add $(cat "$repo/packages.txt"); then
	# apk also fails when a package only complained while installing
	apk info -e $(cat "$repo/packages.txt") >/dev/null || die "some packages were not installed"
	warn "apk reported errors above, but every package is installed"
fi
extra=$(sort -u /etc/apk/world | grep -vxF -f "$repo/packages.txt" || true)
if [ -n "$extra" ]; then
	echo "Not part of this setup, removing:" $extra
	# shellcheck disable=SC2086
	for p in $extra; do
		# one at a time, so a problem with one does not keep the others
		apk del "${p%%[=<>~@]*}" || true
		! grep -qxF "$p" /etc/apk/world || warn "could not remove $p"
	done
fi

say "User"
if ! id "$user" >/dev/null 2>&1; then
	echo "Choose a password for $user:"
	adduser -g "Linux User" -s /bin/zsh "$user"
fi
for g in wheel audio input video netdev rtkit; do
	id -nG "$user" | tr ' ' '\n' | grep -qx "$g" || addgroup "$user" "$g"
done
sed -i "s|^\($user:.*:\)[^:]*\$|\1/bin/zsh|" /etc/passwd

say "System files"
find "$repo/etc" -type f | while read -r f; do
	put "$f" "/etc/${f#"$repo"/etc/}"
done
put "$repo/usr/local/sbin/usb-mount" /usr/local/sbin/usb-mount
chmod 755 /usr/local/sbin/usb-mount
put "$repo/usr/local/sbin/conservation" /usr/local/sbin/conservation
chmod 755 /usr/local/sbin/conservation
chmod 755 /etc/acpi/handler.sh
chmod 600 /etc/doas.d/*.conf
for f in /etc/doas.d/*.conf; do
	doas -C "$f" || die "$f is not valid, fix it before closing this root shell"
done
awk '$2 == "/tmp" { f = 1 } END { exit !f }' /etc/fstab ||
	printf 'tmpfs\t/tmp\ttmpfs\tnosuid,nodev\t0\t0\n' >> /etc/fstab
# clear the startup messages before showing the login prompt
esc=$(printf '\033')
grep -q "$esc" /etc/issue || sed -i "1s/^/${esc}[H${esc}[2J${esc}[3J/" /etc/issue
# no login prompt on the serial port, this laptop has none
sed -i "s/^ttyS0::/#&/" /etc/inittab
[ "$(readlink /etc/localtime)" = "/etc/zoneinfo/$timezone" ] ||
	setup-timezone "$timezone" || warn "could not set the timezone"

say "Wi-Fi"
# keep the networks saved by the base install, and let wifi-menu manage them
wpa=/etc/wpa_supplicant/wpa_supplicant.conf
umask 077
[ -f $wpa ] || : > $wpa
{
	echo "ctrl_interface=DIR=/run/wpa_supplicant GROUP=netdev"
	echo "update_config=1"
	grep -vE '^(ctrl_interface|ctrl_interface_group|update_config)=' $wpa || true
} > $wpa.new
mv $wpa.new $wpa
umask 022
grep -q '^network=' $wpa || echo "No network saved yet: pick one in the Wi-Fi menu after the reboot."

say "Services"
while read -r level svc; do
	[ -e "/etc/runlevels/$level/$svc" ] && continue
	rc-update -q add "$svc" "$level" || warn "could not enable $svc"
done < "$repo/services.txt"
for path in /etc/runlevels/*/*; do
	[ -L "$path" ] || continue
	svc=${path##*/} level=${path%/*} level=${level##*/}
	grep -qx "$level $svc" "$repo/services.txt" && continue
	echo "disabling $svc ($level)"
	rc-update -q del "$svc" "$level" || warn "could not disable $svc"
done

say "Home folder"
find "$repo/home" -type f | while read -r f; do
	old=$home/${f#"$repo"/home/}
	[ -e "$old" ] && ! cmp -s "$f" "$old" || continue
	mkdir -p "$backup$(dirname "$old")"
	cp -p "$old" "$backup$old"
done
stage=$(mktemp -d)
cp -a "$repo/home/." "$stage/"
chown -R "$user:$user" "$stage"
as_user "cp -a '$stage/.' '$home/'
	mkdir -p ~/vault/documents ~/vault/downloads ~/.local/state/zsh ~/projects/scratch"
chmod 755 "$home"

say "Cursor"
# the white Capitaine, used in dark mode; Alpine only packages the dark one
[ -d "$home/.local/share/icons/capitaine-cursors-light" ] ||
	as_user "mkdir -p ~/.local/share/icons && tar -xzf - -C ~/.local/share/icons" \
		< "$repo/cursors/capitaine-cursors-light-r4.tar.gz" ||
	warn "the white cursor was not installed"
# Qt programs (Flameshot, qBittorrent) only look for cursors in ~/.icons
[ -e "$home/.icons" ] || as_user "ln -s .local/share/icons ~/.icons" ||
	warn "could not link ~/.icons, Qt programs will show the wrong cursor"

say "oh-my-zsh"
[ -d "$home/.oh-my-zsh" ] ||
	as_user "git clone -q --depth 1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh" ||
	warn "oh-my-zsh was not installed"

say "Neovim"
as_user "nvim --headless '+PlugInstall --sync' +qa" >/dev/null 2>&1 &&
	[ -d "$home/.config/nvim/plugged/nvim-lspconfig" ] ||
	warn "the Neovim plugins were not installed, run :PlugInstall in nvim"
# ty checks Python code in Neovim
[ -x "$home/.local/bin/ty" ] ||
	as_user "python3 -m venv ~/.local/share/ty && ~/.local/share/ty/bin/pip install -q ty &&
		mkdir -p ~/.local/bin && ln -sf ~/.local/share/ty/bin/ty ~/.local/bin/ty" ||
	warn "ty was not installed (Neovim works without it)"

say "spotatui"
# Spotify player, not packaged in Alpine. To update it, change the version and run this again.
# Also rebuilt when it does not start, such as after an Alpine upgrade with a new OpenSSL.
spotatui=0.50.0
if [ "$(as_user '~/.local/bin/spotatui --version' 2>/dev/null)" != "spotatui $spotatui" ]; then
	# built from source; the build tools and files are removed afterwards. Self-update is left
	# out: it could install a version that does not run on Alpine
	if apk add -q -t .spotatui-build cargo g++ make cmake pkgconf alsa-lib-dev openssl-dev; then
		echo "Building, this takes several minutes"
		as_user "cd; b=~/.cache/spotatui-build
			OPENSSL_NO_VENDOR=1 CARGO_HOME=\$b/cargo CARGO_TARGET_DIR=\$b/target \\
			cargo install -q --locked --force --root ~/.local spotatui --version $spotatui \\
				--no-default-features --features tui,streaming" ||
			warn "spotatui was not built"
	else
		warn "spotatui's build tools were not installed"
	fi
	rm -rf "$home/.cache/spotatui-build"
	apk del -q .spotatui-build || true
fi

say "Salesforce CLI"
# not packaged in Alpine; npm puts it in ~/.local (home/.npmrc). To update it, change the version
sfcli=2.162.7
case "$(as_user '~/.local/bin/sf --version' 2>/dev/null)" in
	"@salesforce/cli/$sfcli "*) ;;
	*) as_user "cd && npm install -g -q @salesforce/cli@$sfcli" || warn "the Salesforce CLI was not installed" ;;
esac

say "Boot menu"
update-grub || warn "the boot menu was not updated, run update-grub before rebooting"
grep -qi windows /boot/grub/grub.cfg 2>/dev/null ||
	warn "Windows is not in the boot menu (it still starts from the laptop's own boot menu)"

say "Finished"
[ ! -d "$backup" ] || echo "Replaced files were saved in $backup"
[ -z "$problems" ] || printf 'Check these:%s\n' "$problems"
echo "Now reboot, log in as $user and type: x"
