import QtQuick
import Quickshell

Column {
    id: p
    width: parent.width
    spacing: 8

    property string mem: ""
    property var procs: []

    Component.onCompleted: ps.running = true

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: ps.running = true
    }

    Cmd {
        id: ps
        args: ["sh", "-c", "free -m | awk '/^Mem:/{printf \"%.1f / %.1f GB\\n\", $3/1024, $2/1024}'; ps -eo pid=,comm=,pcpu=,pmem= --sort=-pcpu | head -8"]
        onDone: out => {
            const l = out.split("\n")
            p.mem = l[0]
            p.procs = l.slice(1).map(x => x.match(/^\s*(\d+)\s+(.+?)\s+([\d.]+)\s+([\d.]+)$/)).filter(m => m).map(m => ({ pid: m[1], name: m[2], cpu: m[3], mem: m[4] }))
        }
    }

    T {
        text: "System"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Meter {
        width: parent.width
        label: "Processor"
        value: Sys.cpu
        text: Sys.cpu + "%   " + Sys.temp + "°C   " + (Sys.freq / 1000).toFixed(1) + " GHz"
    }

    Meter {
        width: parent.width
        label: "Memory"
        value: Sys.ram
        text: p.mem
    }

    Meter {
        width: parent.width
        label: "Disk"
        value: Sys.disk
        text: Sys.disk + "%"
    }

    T {
        text: "Profile"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Profiles {}

    T {
        text: "Top processes"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Repeater {
        model: p.procs

        Item {
            id: row
            required property var modelData
            width: p.width
            height: 20

            T {
                width: parent.width - 120
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.name
            }

            T {
                x: parent.width - 112
                width: 44
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                text: row.modelData.cpu + "%"
                color: Theme.accent
            }

            T {
                x: parent.width - 64
                width: 44
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                text: row.modelData.mem + "%"
                color: Theme.muted
            }

            T {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: Theme.warn

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: Quickshell.execDetached(["kill", row.modelData.pid])
                }
            }
        }
    }

    Row {
        spacing: 6

        Btn {
            text: "btop"
            icon: ""
            onClicked: Quickshell.execDetached(["foot", "btop"])
        }
    }
}
