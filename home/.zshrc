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

alias x="exec startx"
alias bt="doas rc-service --ifstopped bluetooth start; bluetuith"
alias btoff="doas rc-service --ifstarted bluetooth stop"

export PATH="$HOME/.local/bin:$PATH"
