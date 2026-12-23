#!/bin/sh
export XDG_RUNTIME_DIR="/tmp/runtime-$(id -u)"
export PULSE_SERVER="unix:$XDG_RUNTIME_DIR/pulse/native"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="/tmp/cache-$(id -u)"
export MOZ_USE_XINPUT2=1 # Firefox: the page follows the fingers instead of jumping
mkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"

exec dbus-run-session -- sh -c '
pids=""
# start audio only if it is not already running
if ! wpctl status >/dev/null 2>&1; then
	pipewire >/tmp/pw.log 2>&1 &
	pids="$!"
	# wait (up to 5s) until pipewire accepts connections
	i=0
	while [ $i -lt 50 ] && ! wpctl status >/dev/null 2>&1; do
		sleep 0.1
		i=$((i + 1))
	done
	wireplumber >/tmp/wp.log 2>&1 &
	pids="$! $pids"
	pipewire-pulse >/tmp/pwp.log 2>&1 &
	pids="$! $pids"
fi
bspwm
# stop the audio programs this session started
[ -z "$pids" ] || kill $pids 2>/dev/null
'
