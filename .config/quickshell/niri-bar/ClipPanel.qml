import QtQuick
import Quickshell

Column {
    id: p
    width: parent.width
    spacing: 8

    property var items: []
    readonly property var pins: Pins.items
        .map((t, i) => ({ t: t, i: i }))
        .filter(x => x.t.toLowerCase().includes(find.text.toLowerCase()))

    function load() {
        list.args = ["sh", "-c", "cliphist list | grep -i -F -- \"$0\" | head -60", find.text]
        list.running = true
    }

    function copy(line) {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$0\" | cliphist decode | wl-copy", line])
        Sys.panel = ""
    }

    function copyText(text) {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$0\" | wl-copy", text])
        Sys.panel = ""
    }

    function drop(line) {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$0\" | cliphist delete", line])
        items = items.filter(x => x !== line)
    }

    function pin(line) {
        dec.args = ["sh", "-c", "printf '%s' \"$0\" | cliphist decode", line]
        dec.running = true
    }

    function isBin(line) {
        return /^\d+\t\[\[ binary data/.test(line)
    }

    Component.onCompleted: load()

    Cmd {
        id: list
        onDone: out => p.items = out.split("\n").filter(x => x)
    }

    Cmd {
        id: dec
        onDone: out => Pins.add(out)
    }

    Item {
        width: parent.width
        height: 26

        T {
            anchors.verticalCenter: parent.verticalCenter
            text: "Clipboard"
            color: Theme.muted
            font.weight: Font.DemiBold
        }

        Btn {
            anchors.right: parent.right
            text: "wipe history"
            icon: ""
            confirm: true
            onClicked: {
                Quickshell.execDetached(["cliphist", "wipe"])
                p.items = []
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 28
        radius: 8
        color: Theme.card
        border.color: Theme.accent

        TextInput {
            id: find
            anchors.fill: parent
            anchors.margins: 7
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 11
            focus: true
            onTextChanged: p.load()
            onAccepted: if (view.currentItem) p.copy(p.items[view.currentIndex])
            Keys.onDownPressed: view.incrementCurrentIndex()
            Keys.onUpPressed: view.decrementCurrentIndex()
            Keys.onPressed: e => {
                if (e.key === Qt.Key_P && (e.modifiers & Qt.ControlModifier) && view.currentItem) {
                    p.pin(p.items[view.currentIndex])
                    e.accepted = true
                }
            }
        }
    }

    T {
        visible: p.pins.length > 0
        text: "Pinned"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    ListView {
        visible: p.pins.length > 0
        width: parent.width
        height: Math.min(contentHeight, 150)
        clip: true
        model: p.pins

        delegate: Rectangle {
            id: prow
            required property var modelData
            width: ListView.view.width
            height: 24
            radius: 7
            color: phov.hovered ? Theme.card : "transparent"

            HoverHandler {
                id: phov
            }

            T {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: Theme.accent
            }

            T {
                x: 28
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 60
                text: prow.modelData.t.replace(/\s+/g, " ")
            }

            T {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: Theme.warn

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: Pins.remove(prow.modelData.i)
                }
            }

            MouseArea {
                anchors.fill: parent
                anchors.rightMargin: 28
                onClicked: p.copyText(prow.modelData.t)
            }
        }
    }

    T {
        visible: p.items.length > 0
        text: "History"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    ListView {
        id: view
        width: parent.width
        height: Math.min(contentHeight, 260)
        clip: true
        model: p.items
        currentIndex: 0
        highlightMoveDuration: 0

        delegate: Rectangle {
            id: row
            required property string modelData
            required property int index
            width: ListView.view.width
            height: 24
            radius: 7
            color: ListView.isCurrentItem ? Theme.card : "transparent"

            T {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 66
                text: row.modelData.replace(/^\d+\t/, "").replace(/\s+/g, " ")
            }

            T {
                visible: !p.isBin(row.modelData)
                x: parent.width - 52
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: Theme.muted

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: p.pin(row.modelData)
                }
            }

            T {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: Theme.warn

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: p.drop(row.modelData)
                }
            }

            MouseArea {
                anchors.fill: parent
                anchors.rightMargin: 56
                onClicked: p.copy(row.modelData)
            }
        }
    }

    T {
        visible: p.items.length === 0 && p.pins.length === 0
        text: "Empty"
        color: Theme.muted
    }

    T {
        width: parent.width
        text: "Enter: copy   ctrl+p: pin   pinned entries survive wipe"
        color: Theme.muted
        font.pixelSize: 11
    }
}
