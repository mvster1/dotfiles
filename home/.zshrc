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
# ZSH_THEME="bira"

plugins=(git)

source $ZSH/oh-my-zsh.sh

# start the desktop, unless one is already running (one X session at a time)
x_free() {
	pgrep -x Xorg >/dev/null || return 0
	echo "X is already running (try ctrl + alt + F1). To end it: pkill -x xinit"
	return 1
}
x() { x_free && exec /usr/bin/startx; }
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

# Open Claude Code in a project folder (avoids home-folder trust prompt)
alias claude="cd ~/projects/scratch && ~/.local/bin/claude"

alias py="python3"
