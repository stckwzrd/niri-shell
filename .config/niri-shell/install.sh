#!/bin/sh
set -e
src=$(cd "$(dirname "$0")/../.." && pwd)
if [ "$src" = "$HOME" ]; then
    echo "run this from a clone of the repository, not from your home folder"
    exit 1
fi

sudo pacman -Syu --needed \
    niri quickshell xwayland-satellite xdg-desktop-portal-gnome xdg-desktop-portal-gtk polkit-kde-agent \
    foot fish starship fzf fd ripgrep eza bat zoxide tmux jq fastfetch yazi lazygit git nano libarchive libqalculate \
    hyprlock swayidle gammastep cliphist wl-clipboard brightnessctl playerctl slurp libnotify fuzzel xdg-utils \
    networkmanager bluez-utils pipewire wireplumber upower gpu-screen-recorder imagemagick python curl \
    ttf-jetbrains-mono-nerd inter-font

backup=$HOME/niri-shell-backup/$(date +%Y%m%d-%H%M%S)
cd "$src"
find .config -type f | while read -r f; do
    if [ -e "$HOME/$f" ] && ! cmp -s "$f" "$HOME/$f"; then
        mkdir -p "$backup/${f%/*}"
        cp -a "$HOME/$f" "$backup/$f"
    fi
    mkdir -p "$HOME/${f%/*}"
    cp -a "$f" "$HOME/$f"
done

local=$HOME/.config/niri/local.kdl
if [ ! -e "$local" ]; then
    layout=$(localectl status | sed -n 's/.*X11 Layout: *//p')
    case $layout in
        '' | '(unset)') layout=us ;;
    esac
    printf 'input {\n    keyboard {\n        xkb {\n            layout "%s"\n' "$layout" > "$local"
    case $layout in
        *,*) printf '            options "grp:ctrl_space_toggle"\n' >> "$local" ;;
    esac
    printf '        }\n    }\n}\n' >> "$local"
fi

mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots" "$HOME/.local/state/niri-bar" "$HOME/.config/lazygit"
wall=$HOME/Pictures/Wallpapers/default.jpg
[ -e "$wall" ] || cp .config/niri-shell/wallpaper.jpg "$wall"
state=$HOME/.local/state/niri-bar/settings.json
[ -e "$state" ] || printf '{"wallpaper": "%s", "accent": "#8b7bd8"}\n' "$wall" > "$state"
[ -e "$HOME/.config/foot/tool-colors.ini" ] || sh "$HOME/.config/quickshell/niri-bar/helpers/term-colors.sh" "#8b7bd8"
[ -e "$HOME/.config/lazygit/config.yml" ] || printf 'gui:\n  nerdFontsVersion: "3"\n' > "$HOME/.config/lazygit/config.yml"

niri validate -c "$HOME/.config/niri/config.kdl"
echo
echo "done. log out and choose the Niri session, Meta+F1 shows the keys."
echo "login screen (optional): sudo ~/.config/sddm-niri/install.sh"
[ -d "$backup" ] && echo "your previous files: $backup"
exit 0
