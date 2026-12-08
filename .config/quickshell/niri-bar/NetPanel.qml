import QtQuick
import Quickshell

Column {
    id: p
    width: parent.width
    spacing: 8

    property var nets: []
    property var known: []
    property bool wifiOn: true
    property string pick: ""
    property string msg: ""

    function refresh() {
        scan.running = true
        knownCmd.running = true
        radio.running = true
    }

    function connect(n) {
        msg = "connecting…"
        if (n.active) {
            connectCmd.args = ["nmcli", "connection", "down", "id", n.ssid]
        } else if (known.includes(n.ssid) || !n.secure) {
            connectCmd.args = ["nmcli", "--wait", "15", "dev", "wifi", "connect", n.ssid]
        } else {
            pick = n.ssid
            msg = ""
            return
        }
        connectCmd.running = true
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 8000
        running: true
        repeat: true
        onTriggered: p.refresh()
    }

    Cmd {
        id: scan
        args: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list"]
        onDone: out => {
            const seen = {}
            const list = []
            for (const l of out.split("\n")) {
                if (!l)
                    continue
                const f = l.replace(/\\:/g, "\u0001").split(":").map(x => x.replace(/\u0001/g, ":"))
                if (!f[1])
                    continue
                const n = { ssid: f[1], signal: parseInt(f[2]), secure: !!f[3] && f[3] !== "--", active: f[0] === "*" }
                const old = seen[n.ssid]
                if (!old) {
                    seen[n.ssid] = n
                    list.push(n)
                } else if (n.active || (n.signal > old.signal && !old.active)) {
                    Object.assign(old, n)
                }
            }
            p.nets = list.sort((a, b) => b.active - a.active || b.signal - a.signal)
        }
    }

    Cmd {
        id: knownCmd
        args: ["nmcli", "-t", "-f", "NAME", "connection", "show"]
        onDone: out => p.known = out.split("\n").map(x => x.replace(/\\:/g, ":"))
    }

    Cmd {
        id: radio
        args: ["nmcli", "radio", "wifi"]
        onDone: out => p.wifiOn = out.trim() === "enabled"
    }

    Cmd {
        id: connectCmd
        merge: true
        onDone: out => {
            p.msg = /successfully/.test(out) ? "" : out.trim().split("\n").pop()
            p.pick = ""
            p.refresh()
        }
    }

    Timer {
        id: later
        interval: 1500
        onTriggered: p.refresh()
    }

    T {
        text: "Network"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Row {
        spacing: 6

        Btn {
            text: "Wi-Fi"
            icon: ""
            on: p.wifiOn
            onClicked: {
                Quickshell.execDetached(["nmcli", "radio", "wifi", p.wifiOn ? "off" : "on"])
                p.wifiOn = !p.wifiOn
                later.restart()
            }
        }

        Btn {
            text: "rescan"
            icon: ""
            onClicked: {
                Quickshell.execDetached(["nmcli", "dev", "wifi", "rescan"])
                later.restart()
            }
        }

        Btn {
            text: "editor"
            icon: ""
            onClicked: Quickshell.execDetached(["nm-connection-editor"])
        }
    }

    Repeater {
        model: p.nets.slice(0, 9)

        Rectangle {
            id: row
            required property var modelData
            width: p.width
            height: 26
            radius: 8
            color: modelData.active ? Theme.card : "transparent"

            T {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 90
                text: row.modelData.ssid
                color: row.modelData.active ? Theme.accent : Theme.fg
            }

            T {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: (row.modelData.secure ? "  " : "") + row.modelData.signal + "%"
                color: Theme.muted
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        Quickshell.execDetached(["nmcli", "connection", "delete", "id", row.modelData.ssid])
                        later.restart()
                    } else {
                        p.connect(row.modelData)
                    }
                }
            }
        }
    }

    T {
        visible: p.nets.length === 0
        text: p.wifiOn ? "No networks" : "Wi-fi is off"
        color: Theme.muted
    }

    Row {
        visible: p.pick !== ""
        width: parent.width
        spacing: 6

        Rectangle {
            width: parent.width - go.width - 6
            height: 26
            radius: 8
            color: Theme.card
            border.color: Theme.accent

            TextInput {
                id: pw
                anchors.fill: parent
                anchors.margins: 6
                echoMode: TextInput.Password
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: 11
                onAccepted: go.clicked()
                onVisibleChanged: if (visible) forceActiveFocus()
            }
        }

        Btn {
            id: go
            text: "join"
            onClicked: {
                p.msg = "connecting…"
                connectCmd.args = ["nmcli", "--wait", "20", "dev", "wifi", "connect", p.pick, "password", pw.text]
                pw.text = ""
                connectCmd.running = true
            }
        }
    }

    T {
        visible: p.msg !== ""
        width: parent.width
        text: p.msg
        color: Theme.warn
        wrapMode: Text.Wrap
        maximumLineCount: 2
    }

    T {
        width: parent.width
        text: "Click: connect / disconnect   right click: forget"
        color: Theme.muted
        font.pixelSize: 11
    }
}
