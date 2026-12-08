import QtQuick
import Quickshell

Column {
    id: p
    width: parent.width
    spacing: 8

    function ago(t) {
        const m = Math.round((Date.now() - t) / 60000)
        return m < 1 ? "now" : m < 60 ? m + "m" : m < 1440 ? Math.round(m / 60) + "h" : Math.round(m / 1440) + "d"
    }

    Component.onCompleted: Notifs.unread = 0

    Item {
        width: parent.width
        height: 26

        T {
            anchors.verticalCenter: parent.verticalCenter
            text: "Notifications"
            color: Theme.muted
            font.weight: Font.DemiBold
        }

        Row {
            anchors.right: parent.right
            spacing: 6

            Btn {
                text: "do not disturb"
                icon: ""
                on: Cfg.dnd
                onClicked: Cfg.dnd = !Cfg.dnd
            }

            Btn {
                text: "clear"
                icon: ""
                onClicked: Notifs.clear()
            }
        }
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 380)
        clip: true
        spacing: 6
        model: Notifs.history

        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            property bool open: false
            width: ListView.view.width
            height: Math.max(44, col.implicitHeight + 16)
            radius: 8
            color: Theme.card
            border.color: modelData.critical ? Theme.warn : hov.hovered ? Theme.line : Theme.card

            Behavior on height {
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            HoverHandler {
                id: hov
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton && Notifs.open(row.modelData.entry || "", row.modelData.app))
                        Sys.panel = ""
                    else
                        row.open = !row.open
                }
            }

            Image {
                id: img
                x: 8
                y: 10
                width: 22
                height: 22
                source: row.modelData.icon || ""
                sourceSize.width: 44
                sourceSize.height: 44
                asynchronous: true
            }

            T {
                anchors.centerIn: img
                visible: img.status !== Image.Ready
                text: "\uf0f3"
                color: Theme.accent
                font.pixelSize: 14
            }

            Column {
                id: col
                x: 38
                y: 8
                width: parent.width - 66
                spacing: 2

                T {
                    width: parent.width
                    text: row.modelData.app + "  ·  " + p.ago(row.modelData.time)
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.pixelSize: 11
                }

                T {
                    width: parent.width
                    text: row.modelData.summary
                    textFormat: Text.PlainText
                    font.bold: true
                    wrapMode: row.open ? Text.Wrap : Text.NoWrap
                }

                T {
                    visible: text !== ""
                    width: parent.width
                    text: row.modelData.body
                    textFormat: Text.PlainText
                    color: Theme.muted
                    wrapMode: Text.Wrap
                    maximumLineCount: row.open ? 30 : 2
                }
            }

            T {
                anchors.right: parent.right
                anchors.rightMargin: 8
                y: 8
                text: "\uf00d"
                color: Theme.warn

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: Notifs.remove(row.index)
                }
            }

            T {
                anchors.right: parent.right
                anchors.rightMargin: 8
                y: 28
                text: "\uf0c5"
                color: Theme.muted
                visible: hov.hovered

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: Quickshell.execDetached(["sh", "-c", "printf '%s' \"$0\" | wl-copy", row.modelData.body || row.modelData.summary])
                }
            }
        }
    }

    T {
        visible: Notifs.history.length === 0
        text: "Nothing here"
        color: Theme.muted
    }
}
