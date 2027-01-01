export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="/tmp/cache-$(id -u)"

export XDG_RUNTIME_DIR="/tmp/runtime-1000"
export PULSE_SERVER="unix:$XDG_RUNTIME_DIR/pulse/native"
[ -d "$XDG_RUNTIME_DIR" ] || { mkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"; }

setopt hist_ignore_dups share_history
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=5000
SAVEHIST=5000

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

plugins=(git)

source $ZSH/oh-my-zsh.sh

# start the desktop, unless one is already running (one X session at a time)
x_free() {
	pgrep -x Xorg >/dev/null || return 0
	echo "X is already running (try ctrl + alt + F1). To end it: pkill -x xinit"
	return 1
}
x() { x_free && exec "$HOME/.local/bin/startx"; }
startx() { x_free && command startx "$@"; }
bt() { # start bluetooth, wait (up to 5s) for the adapter, open bluetuith
	doas rc-service --ifstopped bluetooth start || return
	local i
	for i in {1..25}; do
		timeout 1 bluetoothctl list </dev/null 2>/dev/null | grep -q Controller && break
		sleep 0.2
	done
	bluetuith
}
alias btoff="doas rc-service --ifstarted bluetooth stop"
alias vi=nvim
alias v=nvim
alias vim=nvim
alias spotify=spotatui
alias getcover="python /home/f9c6d9/vault/projects/py-cover-fetcher/main.py"

export PATH="$HOME/.local/bin:$PATH"

# copy a file's contents to the clipboard: copy <filename>
alias copy="xclip -selection clipboard -in"

alias uptime="fastfetch | grep 'Uptime'"

# copy a file's full path to the clipboard: cppath <filename>
cppath() {
	[[ -e $1 ]] || { print -u2 "cppath: no such file: $1"; return 1; }
	print -rn -- ${1:a} | xclip -selection clipboard
}

alias py="python3"

alias claude="/home/f9c6d9/.local/bin/claude"

alias archdesk="ssh 'f9c6d9@LAN_IP'"
alias nearmint="cd /home/f9c6d9/vault/projects/nearmint-online && /home/f9c6d9/.local/bin/claude --resume c502cb19-eb94-4cc3-8ef7-063aa4ea6259"
# Tailscale on demand (not a boot service): tson to reach archdesk from anywhere, tsoff to stop it
tson() {
  sudo sh -c 'modprobe tun; mkdir -p /var/run/tailscale
    pgrep -x tailscaled >/dev/null || { setsid tailscaled --state=/var/lib/tailscale/tailscaled.state --socket=/var/run/tailscale/tailscaled.sock >/var/log/tailscaled-ondemand.log 2>&1 </dev/null & sleep 3; }
    tailscale up'
}
tsoff() { sudo sh -c 'tailscale down; pkill -x tailscaled'; }
alias archaway="ssh -o HostKeyAlias=LAN_IP -J u0_a176@TAILSCALE_IP:8022 f9c6d9@LAN_IP"  # from outside home, through the phone; tson first
alias nearmint-db="ssh -t phone 'cd nearmint-online && sqlite3 -box game.db'"  # the live database on the phone; .quit to leave
