#!/bin/sh
# build.sh: build mpris-scrobbler (Last.fm) into ~/.local. Not packaged in Alpine.
# Runs as the normal user; install.sh calls it with the build tools installed.
#
# fix.patch: the start time was missing when a song started from stopped, so Last.fm
# ignored it; and pausing after a song was submitted could submit it twice.

set -eu
version=v0.5.10
here=$(cd "$(dirname "$0")" && pwd)
src=$HOME/.local/src/mpris-scrobbler

rm -rf "$src"
git -c advice.detachedHead=false clone -q --depth 1 -b $version https://github.com/mariusor/mpris-scrobbler.git "$src"
cd "$src"
git apply "$here/fix.patch"
meson setup build --buildtype=release --prefix="$HOME/.local" >/dev/null
ninja -C build >/dev/null
mkdir -p "$HOME/.local/bin"
for f in mpris-scrobbler mpris-scrobbler-signon; do
	install -m 755 "$(find build -maxdepth 2 -type f -name $f)" "$HOME/.local/bin/$f"
done
