import QtQuick
import Quickshell.Bluetooth

Column {
    id: p
    width: parent.width
    spacing: 8

    readonly property var ad: Bluetooth.defaultAdapter
    readonly property var devs: Bluetooth.devices.values
        .filter(d => d.name && (d.paired || d.connected || (p.ad && p.ad.discovering)))
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired)

    Component.onDestruction: {
        if (ad && ad.discovering)
            ad.discovering = false
    }

    T {
        text: "Bluetooth"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Row {
        spacing: 6

        Btn {
            text: p.ad && p.ad.enabled ? "on" : "off"
            icon: ""
            on: p.ad ? p.ad.enabled : false
            onClicked: if (p.ad) Sys.toggleBt(p.ad)
        }

        Btn {
            visible: p.ad && p.ad.enabled
            text: p.ad && p.ad.discovering ? "scanning…" : "scan"
            icon: ""
            on: p.ad ? p.ad.discovering : false
            onClicked: if (p.ad) p.ad.discovering = !p.ad.discovering
        }
    }

    Repeater {
        model: p.devs

        Rectangle {
            id: row
            required property var modelData
            width: p.width
            height: 26
            radius: 8
            color: modelData.connected ? Theme.card : "transparent"

            T {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 100
                text: row.modelData.name
                color: row.modelData.connected ? Theme.accent : Theme.fg
            }

            T {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: (row.modelData.batteryAvailable ? Math.round(row.modelData.battery * 100) + "%  " : "") + (row.modelData.connected ? "connected" : row.modelData.paired ? "paired" : "new")
                color: Theme.muted
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    const d = row.modelData
                    if (mouse.button === Qt.RightButton)
                        d.forget()
                    else if (d.connected)
                        d.disconnect()
                    else if (d.paired)
                        d.connect()
                    else
                        d.pair()
                }
            }
        }
    }

    T {
        visible: p.devs.length === 0
        text: p.ad && p.ad.enabled ? "No devices, press scan" : "Bluetooth is off"
        color: Theme.muted
    }

    T {
        width: parent.width
        text: "Click: connect / disconnect   right click: forget"
        color: Theme.muted
        font.pixelSize: 11
    }
}
