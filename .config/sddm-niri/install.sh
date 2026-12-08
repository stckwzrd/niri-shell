#!/bin/sh
set -e
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
home=$(getent passwd "$SUDO_USER" | cut -d: -f6)
src=$(dirname "$(readlink -f "$0")")/theme
dest=/usr/share/sddm/themes/niri-lock
state=$home/.local/state/niri-bar/settings.json
wall=$(jq -r '.wallpaper // ""' "$state" 2>/dev/null || true)
accent=$(jq -r '.accent // "#8b7bd8"' "$state" 2>/dev/null || echo "#8b7bd8")

install -d "$dest/fonts"
install -m644 "$src/Main.qml" "$src/metadata.desktop" "$dest/"
for font in "$home"/.local/share/fonts/Inter/Inter-Regular.ttf "$home"/.local/share/fonts/Inter/Inter-Medium.ttf "$home"/.local/share/fonts/Inter/Inter-Bold.ttf; do
    [ -e "$font" ] && install -m644 "$font" "$dest/fonts/"
done
[ -n "$wall" ] && install -m644 "$wall" "$dest/wall"
printf '[General]\naccent=%s\nbackground=wall\n' "$accent" > "$dest/theme.conf"

install -d /etc/sddm.conf.d
printf '[Theme]\nCurrent=niri-lock\n' > /etc/sddm.conf.d/zz-niri-lock.conf
echo "installed. undo: sudo rm /etc/sddm.conf.d/zz-niri-lock.conf"
