#!/bin/sh
w=$(niri msg --json windows | jq -r '.[] | select(.app_id == "dropterm") | "\(.id) \(.is_focused)"')
if [ -n "$w" ]; then
    niri msg action close-window --id "${w%% *}"
    [ "${w#* }" = true ] && exit
fi
exec foot --app-id=dropterm tmux -L drop -f "$HOME/.config/tmux/drop.conf" new -A -s drop
