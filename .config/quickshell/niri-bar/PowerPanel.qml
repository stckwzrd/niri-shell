import QtQuick
import Quickshell
import Quickshell.Services.UPower

Column {
    id: p
    width: parent.width
    spacing: 10

    property int limit: 100
    property int bri: Sys.bri
    readonly property var dev: UPower.displayDevice

    function fmt(s) {
        if (!s || s <= 0)
            return ""
        const h = Math.floor(s / 3600)
        const m = Math.round((s % 3600) / 60)
        return (h ? h + "h " : "") + m + "m"
    }

    property bool canLimit: false

    Cmd {
        id: read
        args: ["sh", "-c", "for f in /sys/class/power_supply/BAT*/charge_control_end_threshold; do [ -w $f ] && cat $f; done"]
        onDone: out => {
            p.canLimit = out.trim() !== ""
            p.limit = parseInt(out) || 100
        }
        Component.onCompleted: running = true
    }

    Timer {
        id: briTimer
        interval: 60
        onTriggered: Quickshell.execDetached(["brightnessctl", "set", Math.max(1, p.bri) + "%"])
    }

    T {
        text: "Power"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Row {
        spacing: 10

        T {
            text: Sys.cap + "%"
            font.pixelSize: 24
            font.bold: true
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            T {
                text: Sys.chg ? "Plugged in" : "On battery"
                color: Sys.chg ? Theme.accent : Theme.fg
            }

            T {
                color: Theme.muted
                text: {
                    const t = Sys.chg ? p.dev.timeToFull : p.dev.timeToEmpty
                    const r = Math.abs(p.dev.changeRate).toFixed(1) + " W"
                    return (p.fmt(t) ? p.fmt(t) + (Sys.chg ? " to full" : " left") + "  " : "") + r
                }
            }
        }
    }

    T {
        text: "Profile"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Profiles {}

    Item {
        visible: p.canLimit
        width: parent.width
        height: 14

        T {
            text: "Charge limit"
            color: Theme.muted
            font.weight: Font.DemiBold
        }

        T {
            anchors.right: parent.right
            text: p.limit + "%"
        }
    }

    Slider {
        visible: p.canLimit
        width: parent.width
        from: 40
        to: 100
        value: p.limit
        onMoved: v => p.limit = Math.round(v / 5) * 5
        onReleased: v => Quickshell.execDetached([Quickshell.shellDir + "/helpers/set-charge-limit.sh", String(p.limit)])
    }

    Item {
        width: parent.width
        height: 14

        T {
            text: "Brightness"
            color: Theme.muted
            font.weight: Font.DemiBold
        }

        T {
            anchors.right: parent.right
            text: p.bri + "%"
        }
    }

    Slider {
        width: parent.width
        from: 1
        value: p.bri
        onMoved: v => {
            p.bri = Math.round(v)
            briTimer.restart()
        }
    }

    Flow {
        width: parent.width
        spacing: 6

        Btn {
            text: "lock"
            icon: ""
            onClicked: {
                Sys.panel = ""
                Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/lock.sh"])
            }
        }

        Btn {
            text: "sleep"
            icon: ""
            onClicked: Quickshell.execDetached(["systemctl", "suspend"])
        }

        Btn {
            text: "reboot"
            icon: ""
            confirm: true
            onClicked: Quickshell.execDetached(["systemctl", "reboot"])
        }

        Btn {
            text: "off"
            icon: ""
            confirm: true
            onClicked: Quickshell.execDetached(["systemctl", "poweroff"])
        }

        Btn {
            text: "exit"
            icon: ""
            confirm: true
            onClicked: Quickshell.execDetached(["niri", "msg", "action", "quit", "--skip-confirmation"])
        }
    }
}
