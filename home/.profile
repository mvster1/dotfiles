export PATH="$HOME/.local/bin:$PATH"
export USE_BUILTIN_RIPGREP=0

export XDG_RUNTIME_DIR="/tmp/runtime-1000"
export PULSE_SERVER="unix:$XDG_RUNTIME_DIR/pulse/native"
mkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"
