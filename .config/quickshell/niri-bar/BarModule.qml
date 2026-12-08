import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.SystemTray
import QtQuick

Item {
    id: m
    property string mod
    property string output
    property var shell
    property var win

    function tog(name) {
        Sys.toggle(name, output, m.mapToItem(null, m.width / 2, 0).x)
    }

    implicitWidth: loader.implicitWidth
    implicitHeight: Theme.bar
    visible: mod === "rec" ? Rec.on : mod === "media" ? Media.has : true

    Loader {
        id: loader
        anchors.verticalCenter: parent.verticalCenter
        sourceComponent: ({ ws: wsC, rec: recC, media: mediaC, cpu: cpuC, ram: ramC, disk: diskC, vol: volC, mic: micC, bri: briC, net: netC, bt: btC, bat: batC, tray: trayC, lang: langC, clip: clipC, notif: notifC, set: setC, clock: clockC, launch: launchC, power: powerC, lock: lockC, wall: wallC, shot: shotC, record: recordC, sep: sepC, quick: quickC })[m.mod] || customC
    }

    Component {
        id: wsC

        Item {
            id: ws
            readonly property var list: Sys.workspaces
                .filter(w => w.output === m.output && w.idx <= 6)
                .sort((a, b) => a.idx - b.idx)
            readonly property int cell: Math.round(26 * Theme.s)
            readonly property int active: list.findIndex(w => w.is_active)
            width: list.length * cell
            height: Math.round(22 * Theme.s)

            Rectangle {
                visible: ws.active >= 0
                x: ws.active * ws.cell
                width: ws.cell - 4
                height: ws.height
                radius: 3
                color: Theme.accent

                Behavior on x {
                    NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
                }
            }

            Repeater {
                model: ws.list

                Item {
                    required property var modelData
                    required property int index
                    x: index * ws.cell
                    width: ws.cell - 4
                    height: ws.height

                    T {
                        anchors.centerIn: parent
                        text: parent.modelData.idx
                        color: parent.modelData.is_active ? Theme.bg : Theme.dim
                        font.pixelSize: 11 * Theme.s

                        Behavior on color {
                            ColorAnimation { duration: 180 }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", String(parent.modelData.idx)])
                    }
                }
            }
        }
    }

    Component {
        id: recC

        BarItem {
            tip: "Recording, click to stop"
            icon: "\uf111"
            iconColor: Theme.warn
            text: Rec.time
            onClicked: Rec.stop()
        }
    }

    Component {
        id: mediaC

        BarItem {
            tip: Media.title
            icon: Media.playing ? "\uf04b" : "\uf04c"
            iconColor: Media.playing ? Theme.accent : Theme.muted
            text: Media.title.length > 26 ? Media.title.slice(0, 25) + "…" : Media.title
            onClicked: m.tog("media")
        }
    }

    Component {
        id: cpuC

        BarItem {
            tip: "Processor " + Sys.cpu + "%, " + Sys.temp + " °C"
            icon: ""
            text: Sys.cpu + "% " + Sys.temp + "°"
            onClicked: m.tog("cpu")
        }
    }

    Component {
        id: ramC

        BarItem {
            tip: "Memory " + Sys.ram + "% used"
            icon: ""
            text: Sys.ram + "%"
            onClicked: m.tog("cpu")
        }
    }

    Component {
        id: diskC

        BarItem {
            tip: "Disk " + Sys.disk + "% full"
            icon: ""
            text: Sys.disk + "%"
            onClicked: m.tog("cpu")
        }
    }

    Component {
        id: volC

        BarItem {
            tip: Sys.volMuted ? "Sound muted" : "Volume " + Sys.vol + "%, scroll to change"
            icon: Sys.volMuted ? "" : ""
            iconColor: Sys.volMuted ? Theme.dim : Theme.muted
            text: Sys.volMuted ? "" : Sys.vol + "%"
            onClicked: m.tog("vol")
            onScrolled: d => m.shell.setVol(Sys.sink ? Sys.sink.audio : null, d)
        }
    }

    Component {
        id: micC

        BarItem {
            tip: Sys.micMuted ? "Microphone muted" : "Microphone " + Sys.mic + "%, scroll to change"
            icon: Sys.micMuted ? "" : ""
            iconColor: Sys.micMuted ? Theme.dim : Theme.muted
            onClicked: m.tog("vol")
            onScrolled: d => m.shell.setVol(Sys.source ? Sys.source.audio : null, d)
        }
    }

    Component {
        id: briC

        BarItem {
            tip: "Brightness " + Sys.bri + "%, scroll to change"
            icon: ""
            text: Sys.bri + "%"
            onClicked: m.tog("pow")
            onScrolled: d => m.shell.bri(d * 5)
        }
    }

    Component {
        id: netC

        BarItem {
            tip: Sys.netType === "w" ? "Wi-Fi " + Sys.netName : Sys.netType === "e" ? "Wired network" : "No network"
            icon: Sys.netType === "w" ? "" : Sys.netType === "e" ? "" : ""
            text: Sys.netName.length > 14 ? Sys.netName.slice(0, 13) + "…" : Sys.netName
            onClicked: m.tog("net")
        }
    }

    Component {
        id: btC

        BarItem {
            tip: {
                if (!Bluetooth.defaultAdapter || !Bluetooth.defaultAdapter.enabled)
                    return "Bluetooth off"
                const names = Bluetooth.devices.values.filter(d => d.connected).map(d => d.name)
                return names.length ? "Bluetooth: " + names.join(", ") : "Bluetooth on, nothing connected"
            }
            icon: ""
            iconColor: Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled ? Theme.muted : Theme.dim
            text: {
                const n = Bluetooth.devices.values.filter(d => d.connected).length
                return n ? String(n) : ""
            }
            onClicked: m.tog("bt")
        }
    }

    Component {
        id: batC

        BarItem {
            tip: "Battery " + Sys.cap + "%, " + (Sys.chg ? "plugged in" : "on battery")
            icon: Sys.chg ? "" : Sys.cap > 80 ? "" : Sys.cap > 55 ? "" : Sys.cap > 30 ? "" : Sys.cap > 10 ? "" : ""
            iconColor: Sys.chg ? Theme.accent : Sys.cap <= 15 ? Theme.warn : Theme.muted
            text: Sys.cap + "%"
            onClicked: m.tog("pow")
        }
    }

    Component {
        id: trayC

        Row {
            spacing: 6

            Repeater {
                model: SystemTray.items

                Item {
                    required property var modelData
                    width: Math.round(18 * Theme.s)
                    height: Math.round(30 * Theme.s)

                    Image {
                        anchors.centerIn: parent
                        width: Math.round(16 * Theme.s)
                        height: Math.round(16 * Theme.s)
                        source: parent.modelData.icon
                        sourceSize.width: Math.round(16 * Theme.s)
                        sourceSize.height: Math.round(16 * Theme.s)
                    }

                    BarTip {
                        text: parent.modelData.tooltipTitle || parent.modelData.title
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        onClicked: m => {
                            const it = parent.modelData
                            if (m.button === Qt.LeftButton && !it.onlyMenu)
                                it.activate()
                            else if (m.button === Qt.MiddleButton)
                                it.secondaryActivate()
                            else if (it.hasMenu)
                                it.display(m.win, parent.mapToItem(null, 0, 0).x, 0)
                        }
                    }
                }
            }
        }
    }

    Component {
        id: langC

        BarItem {
            tip: "Layout: " + (Sys.layouts[Sys.layoutIdx] || "") + "  (Ctrl+Space)"
            text: ({ German: "DE", Russian: "RU" })[Sys.layouts[Sys.layoutIdx]] || (Sys.layouts[Sys.layoutIdx] || "").slice(0, 2).toUpperCase()
            onClicked: Quickshell.execDetached(["niri", "msg", "action", "switch-layout", "next"])
        }
    }

    Component {
        id: clipC

        BarItem {
            tip: "Clipboard history  (Meta+V)"
            icon: ""
            onClicked: m.tog("clip")
        }
    }

    Component {
        id: notifC

        BarItem {
            tip: (Cfg.dnd ? "Do not disturb" : "Notifications") + "  (Meta+N)"
            icon: Cfg.dnd ? "" : ""
            iconColor: Cfg.dnd ? Theme.dim : Notifs.unread ? Theme.accent : Theme.muted
            text: Notifs.unread ? String(Notifs.unread) : ""
            onClicked: m.tog("notif")
        }
    }

    Component {
        id: setC

        BarItem {
            tip: "Settings  (Meta+,)"
            icon: ""
            onClicked: m.tog("set")
        }
    }

    Component {
        id: clockC

        Item {
            implicitWidth: when.implicitWidth
            implicitHeight: Theme.bar

            SystemClock {
                id: clock
                precision: SystemClock.Minutes
            }

            BarTip {
                text: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
            }

            Row {
                id: when
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                T {
                    text: Qt.formatDateTime(clock.date, "ddd d MMM")
                    color: Theme.muted
                    font.family: Theme.ui
                    font.pixelSize: 11.5 * Theme.s
                }

                T {
                    text: Qt.formatDateTime(clock.date, Cfg.h24 ? "HH:mm" : "h:mm AP")
                    font.family: Theme.ui
                    font.pixelSize: 11.5 * Theme.s
                    font.weight: Font.Bold
                    font.features: ({ tnum: 1 })
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: m.tog("cal")
            }
        }
    }

    Component {
        id: launchC

        BarItem {
            tip: "Apps  (Meta+Space)"
            icon: "\uf002"
            onClicked: m.tog("launch")
        }
    }

    Component {
        id: powerC

        BarItem {
            tip: "Power and battery"
            icon: "\uf011"
            onClicked: m.tog("pow")
        }
    }

    Component {
        id: lockC

        BarItem {
            tip: "Lock screen  (Meta+L)"
            icon: "\uf023"
            onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/lock.sh"])
        }
    }

    Component {
        id: wallC

        BarItem {
            tip: "Wallpaper  (Meta+Ctrl+W)"
            icon: "\uf03e"
            onClicked: Sys.picker = m.output
        }
    }

    Component {
        id: shotC

        BarItem {
            tip: "Screenshot  (Print)"
            icon: "\uf030"
            onClicked: Quickshell.execDetached(["niri", "msg", "action", "screenshot"])
        }
    }

    Component {
        id: recordC

        BarItem {
            tip: "Screen recording  (Meta+R)"
            icon: "\uf03d"
            onClicked: m.tog("rec")
        }
    }

    Component {
        id: quickC

        BarItem {
            tip: "Quick toggles  (Meta+A)"
            icon: "\uf1de"
            onClicked: m.tog("quick")
        }
    }

    Component {
        id: sepC

        Rectangle {
            width: 1
            height: Math.round(14 * Theme.s)
            color: Theme.line
        }
    }

    Component {
        id: customC

        BarItem {
            tip: btn.cmd || ""
            readonly property var btn: Cfg.barButtons.find(b => b.id === m.mod) || {}
            icon: btn.icon || ""
            text: btn.label || ""
            onClicked: Quickshell.execDetached(["sh", "-c", btn.cmd])
        }
    }
}
