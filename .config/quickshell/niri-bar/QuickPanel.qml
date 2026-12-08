import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.UPower

Column {
    id: p
    width: parent.width
    spacing: 10

    property bool wifiOn: true
    property bool hasGamma: true
    property bool editing: false
    property int bri: Sys.bri
    property int temp: Cfg.nightTemp
    readonly property var ad: Bluetooth.defaultAdapter
    readonly property var all: ["wifi", "bt", "dnd", "night", "awake", "mic", "sound", "power", "wall", "shot", "record", "lock"]
    readonly property var ids: editing ? Array.from(Cfg.quickTiles).concat(all.filter(id => !Cfg.quickTiles.includes(id))) : Cfg.quickTiles

    function info(id) {
        const btName = Bluetooth.devices.values.filter(d => d.connected).map(d => d.name).join(", ")
        const profile = PowerProfiles.profile === PowerProfile.PowerSaver ? "Saver" : PowerProfiles.profile === PowerProfile.Performance ? "Fast" : "Balanced"
        switch (id) {
        case "wifi": return { icon: "", title: "Wi-Fi", note: wifiOn ? Sys.netName : "Off", on: wifiOn, more: "net" }
        case "bt": return { icon: "", title: "Bluetooth", note: ad && ad.enabled ? btName || "On" : "Off", on: !!ad && ad.enabled, more: "bt", missing: !ad }
        case "dnd": return { icon: "", title: "Do not disturb", note: Cfg.dnd ? "Popups hidden" : "Off", on: Cfg.dnd, more: "notif" }
        case "night": return { icon: "", title: "Night light", note: !hasGamma ? "Needs gammastep" : Cfg.night ? Cfg.nightTemp + " K" : "Off", on: Cfg.night && hasGamma, missing: !hasGamma }
        case "awake": return { icon: "", title: "Stay awake", note: Cfg.caffeine ? "No lock" : "Off", on: Cfg.caffeine, more: "set" }
        case "mic": return { icon: Sys.micMuted ? "" : "", title: "Microphone", note: Sys.micMuted ? "Muted" : "Live", on: !Sys.micMuted, more: "vol", missing: !Sys.source || !Sys.source.audio }
        case "sound": return { icon: "", title: "Sound", note: Sys.volMuted ? "Muted" : Sys.vol + "%", on: !Sys.volMuted, more: "vol", missing: !Sys.sink || !Sys.sink.audio }
        case "power": return { icon: "", title: "Power mode", note: profile, on: false, more: "pow" }
        case "wall": return { icon: "", title: "Wallpaper", note: "Choose", on: false }
        case "shot": return { icon: "", title: "Screenshot", note: "Select area", on: false }
        case "record": return { icon: "", title: "Record", note: Rec.on ? Rec.time : "Screen", on: Rec.on, more: "rec" }
        case "lock": return { icon: "", title: "Lock", note: "Meta+L", on: false }
        }
        return { icon: "", title: id, note: "", on: false }
    }

    function press(id) {
        switch (id) {
        case "wifi":
            Quickshell.execDetached(["nmcli", "radio", "wifi", wifiOn ? "off" : "on"])
            wifiOn = !wifiOn
            break
        case "bt": Sys.toggleBt(ad); break
        case "dnd": Cfg.dnd = !Cfg.dnd; break
        case "night": Cfg.night = !Cfg.night; break
        case "awake": Cfg.caffeine = !Cfg.caffeine; break
        case "mic": Sys.source.audio.muted = !Sys.source.audio.muted; break
        case "sound": Sys.sink.audio.muted = !Sys.sink.audio.muted; break
        case "power":
            PowerProfiles.profile = PowerProfiles.profile === PowerProfile.PowerSaver ? PowerProfile.Balanced
                : PowerProfiles.profile === PowerProfile.Balanced && PowerProfiles.hasPerformanceProfile ? PowerProfile.Performance
                : PowerProfile.PowerSaver
            break
        case "wall":
            Sys.picker = Sys.panelOut
            Sys.panel = ""
            break
        case "shot":
            Sys.panel = ""
            Quickshell.execDetached(["niri", "msg", "action", "screenshot"])
            break
        case "record": Sys.drill("rec"); break
        case "lock":
            Sys.panel = ""
            Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/lock.sh"])
            break
        }
    }

    function flip(id) {
        const a = Array.from(Cfg.quickTiles)
        const i = a.indexOf(id)
        if (i < 0)
            a.push(id)
        else
            a.splice(i, 1)
        Cfg.quickTiles = a
    }

    function move(id, j) {
        const a = Array.from(Cfg.quickTiles)
        const i = a.indexOf(id)
        if (i < 0)
            return
        a.splice(i, 1)
        a.splice(Math.max(0, Math.min(a.length, j)), 0, id)
        Cfg.quickTiles = a
    }

    Cmd {
        args: ["nmcli", "radio", "wifi"]
        onDone: out => p.wifiOn = out.trim() === "enabled"
        Component.onCompleted: running = true
    }

    Cmd {
        args: ["sh", "-c", "command -v gammastep"]
        onDone: out => p.hasGamma = out.trim() !== ""
        Component.onCompleted: running = true
    }

    Timer {
        id: briTimer
        interval: 60
        onTriggered: Quickshell.execDetached(["brightnessctl", "set", Math.max(1, p.bri) + "%"])
    }

    T {
        visible: p.editing
        width: parent.width
        text: "Click to show or hide, drag to reorder"
        color: Theme.muted
    }

    Grid {
        id: grid
        width: parent.width
        columns: 2
        spacing: 8

        Repeater {
            model: p.ids

            Tile {
                id: tile
                required property string modelData
                readonly property var d: p.info(modelData)
                readonly property bool shown: Cfg.quickTiles.includes(modelData)

                icon: d.icon
                title: d.title
                note: p.editing ? (shown ? "Shown" : "Hidden") : d.note
                on: p.editing ? shown : d.on
                available: p.editing || !d.missing
                hasMore: !p.editing && !!d.more
                scale: drag.pressed ? 0.96 : 1
                onClicked: p.press(modelData)
                onMore: Sys.drill(d.more)

                MouseArea {
                    id: drag
                    property point start
                    anchors.fill: parent
                    enabled: p.editing
                    visible: p.editing
                    preventStealing: true
                    onPressed: m => start = Qt.point(m.x, m.y)
                    onReleased: m => {
                        if (Math.abs(m.x - start.x) + Math.abs(m.y - start.y) < 8) {
                            Qt.callLater(p.flip, tile.modelData)
                            return
                        }
                        const q = mapToItem(grid, m.x, m.y)
                        const row = Math.max(0, Math.floor(q.y / (tile.height + grid.spacing)))
                        const column = q.x > grid.width / 2 ? 1 : 0
                        Qt.callLater(p.move, tile.modelData, row * 2 + column)
                    }
                }
            }
        }
    }

    Column {
        visible: !p.editing && Cfg.night && p.hasGamma
        width: parent.width

        T {
            text: "Night light warmth  " + p.temp + " K"
            color: Theme.muted
        }

        Slider {
            width: parent.width
            from: 2500
            to: 6000
            value: p.temp
            onMoved: v => p.temp = Math.round(v / 100) * 100
            onReleased: Cfg.nightTemp = p.temp
        }
    }

    Column {
        visible: !p.editing
        width: parent.width
        spacing: 8

        AudioRow {
            width: parent.width
            node: Sys.sink
            label: (node ? node.description || node.name : "") + "  ›"
            onPick: Sys.drill("vol")
        }

        Row {
            width: parent.width
            spacing: 8

            T {
                id: sun
                text: ""
                color: Theme.accent
                font.pixelSize: 14
            }

            Slider {
                width: parent.width - sun.width - level.width - 16
                from: 1
                value: p.bri
                onMoved: v => {
                    p.bri = Math.round(v)
                    briTimer.restart()
                }
            }

            T {
                id: level
                width: 36
                horizontalAlignment: Text.AlignRight
                text: p.bri + "%"
            }
        }
    }

    Item {
        width: parent.width
        height: 28

        Btn {
            icon: p.editing ? "" : ""
            text: p.editing ? "done" : "customize"
            on: p.editing
            onClicked: p.editing = !p.editing
        }

        Btn {
            anchors.right: parent.right
            icon: ""
            text: "all settings"
            onClicked: Sys.drill("set")
        }
    }
}
