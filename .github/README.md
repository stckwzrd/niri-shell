# niri-shell

A complete desktop on top of [niri](https://github.com/YaLTeR/niri): its own bar and panels written in [Quickshell](https://quickshell.org), a lock screen, a login screen and a terminal setup for foot and fish. Made for Arch Linux.

![Desktop](screenshots/desktop.png)

## What is in it

- A top bar you can rearrange with the mouse: right click on it or press Meta+Ctrl+B.
- Panels for sound, network, Bluetooth, power, system load, calendar, notifications, clipboard and music.
- Quick toggles on Meta+A. Choose which tiles you see and drag them into order.
- A launcher that also calculates and converts: `=5 km to miles`, `=100 eur to usd`.
- Clipboard history with pinned entries that survive clearing it.
- Desktop widgets (clock, system, network, music, calendar) that snap to a grid.
- A wallpaper picker with local files and Wallhaven search. The accent colour follows the wallpaper.
- Screen recording, night light, locking after idle time and low battery warnings.
- A frosted terminal with a drop-down mode, fuzzy search and a handful of helper commands.

![Terminal](screenshots/terminal.png)

![Quick toggles](screenshots/quick.png)

## Install

You need Arch Linux (or something close to it), `git` and a user with `sudo`.

```
git clone https://github.com/stckwzrd/niri-shell.git
cd niri-shell
./.config/niri-shell/install.sh
```

The script runs `pacman -Syu` with the packages it needs, so it also upgrades your system. Then it copies the files into `~/.config`. Anything it replaces, for example your own niri or foot config, is saved first to `~/niri-shell-backup/<date>`.

Log out and choose the **Niri** session. Without a display manager, run `niri-session` from a console.

Wi-Fi and Bluetooth controls expect `NetworkManager` and `bluetooth` to be enabled:

```
sudo systemctl enable --now NetworkManager bluetooth
```

## Keys

Meta+F1 shows the full list on screen.

![Key sheet](screenshots/keys.png)

| Key | Action |
|---|---|
| Meta+Enter | terminal |
| Meta+^ (the key left of 1) | drop-down terminal |
| Meta+Space | launcher |
| Meta+A | quick toggles |
| Meta+V | clipboard |
| Meta+N | notifications |
| Meta+, | settings |
| Meta+L | lock |
| Meta+Q | close window |
| Meta+arrows | move focus |
| Meta+G | overview |
| Print | screenshot |
| Meta+R | screen recording |

## Terminal

The setup only applies to foot, other terminals stay as they are. Your `config.fish` is not touched.

| Type | To |
|---|---|
| `z part-of-name` | jump to a folder you have visited |
| `ll`, `lt` | list files, show a tree |
| `y` | browse files and stay in the folder you quit in |
| `lg` | open lazygit |
| `gst`, `gd`, `gl`, `ga`, `gcm`, `gp` | short forms for git, expanded as you type |
| `gb` | switch git branch from a list |
| `fif text` | search inside files and open the match |
| `pkg`, `fk` | find and install a package, pick a process to kill |
| `x archive` | unpack into a new folder |

Ctrl+R searches the history, Ctrl+T finds a file, Alt+C goes to a folder.

## Make it yours

Keyboard layouts, monitors and your own key binds go into `~/.config/niri/local.kdl`. The installer creates it once from your system layout and never overwrites it. For example:

```
output "DP-1" {
    mode "2560x1440@144.000"
}

binds {
    Mod+Shift+T { spawn "telegram-desktop"; }
}
```

The default binds for files, browser and settings start Dolphin, Firefox, Chromium and KDE System Settings. Change them in `~/.config/niri/config.kdl` if you use something else.

Colours, widgets, idle times and the bar are set in the shell itself and stored in `~/.local/state/niri-bar`.

## Optional

- Login screen in the same style: `sudo ~/.config/sddm-niri/install.sh`. It needs SDDM. Undo with `sudo rm /etc/sddm.conf.d/zz-niri-lock.conf`.
- Power modes need `power-profiles-daemon` or `tlp`.
- A Wallhaven API key can be pasted into the wallpaper picker.
- `git-delta` gives nicer diffs.

## Updating and removing

To update, pull and run the installer again. Shipped files are replaced, with a copy of yours in the backup folder. `local.kdl` stays as it is.

To go back, copy your files from `~/niri-shell-backup/<date>` into your home folder and log into your old session.

## License

MIT
