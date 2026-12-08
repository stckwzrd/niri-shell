#!/bin/sh
pidfile="$XDG_RUNTIME_DIR/niri-bar-record.pid"
log="$XDG_RUNTIME_DIR/niri-bar-record.log"
dir="$HOME/Videos/Screencasts"

running() {
    [ -f "$pidfile" ] && grep -q '^gpu-screen' "/proc/$(cat "$pidfile")/comm" 2>/dev/null
}

case "$1" in
status)
    if running; then stat -c %Y "$pidfile"; else echo 0; fi
    ;;
stop)
    running || exit 0
    pid=$(cat "$pidfile")
    kill -INT "$pid"
    while kill -0 "$pid" 2>/dev/null; do sleep 0.2; done
    rm -f "$pidfile"
    notify-send -a Recorder "Recording saved" "$(cat "$pidfile.file")"
    ;;
start)
    running && exit 0
    mode=$2
    audio=$3
    sleep 0.3
    if [ "$mode" = region ]; then
        region=$(slurp -f '%wx%h+%x+%y') || exit 0
        set -- -w region -region "$region"
    else
        set -- -w "$(niri msg --json focused-output | jq -r .name)"
    fi
    [ -n "$audio" ] && set -- "$@" -a "$audio"
    mkdir -p "$dir"
    file="$dir/Screencast_$(date +%Y%m%d_%H%M%S).mp4"
    echo "$file" > "$pidfile.file"
    setsid -f sh -c 'echo $$ > "$0"; exec gpu-screen-recorder "$@"' "$pidfile" "$@" -f 60 -o "$file" > "$log" 2>&1
    sleep 1
    running || notify-send -a Recorder "Recording failed" "$(grep -i error "$log" | tail -1)"
    ;;
esac
