#!/bin/sh
pidof hyprlock >/dev/null && exit
state=~/.local/state/niri-bar/settings.json
accent=$(jq -r '.accent // "#8b7bd8"' $state 2>/dev/null || echo "#8b7bd8")
{
    echo "\$wall = $(jq -r '.wallpaper // ""' $state 2>/dev/null)"
    echo "\$accent = rgb(${accent#?})"
} > ~/.config/hypr/vars.conf
exec hyprlock "$@"
