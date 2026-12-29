#!/bin/sh
# update.sh: copy the current state of this laptop into the repository.
#
#   Run as the normal user, then review and upload:
#     ./update.sh && git diff
#     git add -A && git commit -m "Update" && git push
#
# It refreshes files that are already here and adds new ones from:
#   ~/vault/scripts                everything
#   ~/.local/bin                   scripts only, not programs or links
#   ~/.local/share/applications    launcher entries, except generated ones
#   ~/vault/wallpapers             only the wallpaper set in bspwmrc
# To track another file, copy it once into home/ or etc/ at the same path.
# The repository is public: check new files (?? in the list) before uploading.

set -eu
cd "$(dirname "$0")"
[ "$(id -u)" != 0 ] || { echo "run this as your normal user" >&2; exit 1; }

# the scripts need python3, even when it is only installed because of other packages
{ cat /etc/apk/world; echo python3; } | sort -u > packages.txt
for level in sysinit boot default shutdown; do
	for svc in /etc/runlevels/"$level"/*; do echo "$level ${svc##*/}"; done
done > services.txt

find home etc usr -type f | while read -r f; do
	case "$f" in
		# rewritten by theme-toggle on every switch
		home/.config/alacritty/theme.toml|home/.config/rofi/colors.rasi) continue ;;
		home/.config/xsettingsd/xsettingsd.conf) continue ;;
		home/.local/share/applications/theme-toggle.desktop) continue ;;
		home/.local/share/icons/default/index.theme) continue ;;
		home/*) live=$HOME/${f#home/} ;;
		# kept by hand: only root can read the doas rules
		etc/doas.d/*) continue ;;
		*) live=/$f ;;
	esac
	if [ ! -e "$live" ]; then echo "gone from the system: $f (delete it here too?)"
	elif [ ! -r "$live" ]; then echo "cannot read: $live"
	else cp -L "$live" "$f"; fi
done
# the power menu switches this one; a new install starts with conservation on
sed -i 's/^STOP_CHARGE_THRESH_BAT0=.*/STOP_CHARGE_THRESH_BAT0=1/' etc/tlp.d/10-laptop.conf
# mousepad lists the documents that were open; keep their paths out of here
sed -i "s/^session=.*/session=['1;;+']/" home/.config/glib-2.0/settings/keyfile

# add <file>: start tracking a new file from the home folder
add() {
	new=home/${1#"$HOME"/}
	[ ! -e "$new" ] || return 0
	mkdir -p "${new%/*}"
	cp -p "$1" "$new"
	echo "new: $new"
}
for f in "$HOME"/vault/scripts/*; do
	[ ! -f "$f" ] || add "$f"
done
for f in "$HOME"/.local/bin/*; do
	# links and compiled programs are installed by install.sh
	[ -f "$f" ] && [ ! -L "$f" ] && [ "$(head -c 2 "$f" | tr -d '\0')" = '#!' ] || continue
	add "$f"
done
for f in "$HOME"/.local/share/applications/*.desktop; do
	case "${f##*/}" in picom-toggle.desktop|claude-code-url-handler.desktop) continue ;; esac
	[ ! -f "$f" ] || add "$f"
done
wallpaper=$(sed -n 's|^feh .*\$HOME/\(vault/wallpapers/[^ "]*\).*|\1|p' "$HOME/.config/bspwm/bspwmrc" | head -n 1)
if [ -n "$wallpaper" ] && [ -f "$HOME/$wallpaper" ]; then add "$HOME/$wallpaper"
else echo "wallpaper in bspwmrc not found, add it by hand"; fi

for f in "$HOME"/.config/mozilla/firefox/*.default-release/user.js; do
	[ ! -e "$f" ] || cp "$f" firefox/user.js
done

git status --short
