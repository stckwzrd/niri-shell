import QtQuick

Rectangle {
    id: t
    property string icon
    property string title
    property string note
    property bool on: false
    property bool available: true
    property bool hasMore: false
    signal clicked
    signal more

    width: (parent.width - 8) / 2
    height: 52
    radius: 10
    color: on ? Theme.accent : hov.hovered && available ? Theme.line : Theme.card
    opacity: available ? 1 : 0.5

    Behavior on color {
        ColorAnimation { duration: 140 }
    }

    HoverHandler {
        id: hov
    }

    T {
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        text: t.icon
        color: t.on ? Theme.bg : Theme.muted
        font.pixelSize: 15
    }

    Column {
        x: 38
        width: parent.width - (t.hasMore ? 66 : 46)
        anchors.verticalCenter: parent.verticalCenter

        T {
            width: parent.width
            text: t.title
            color: t.on ? Theme.bg : Theme.fg
            font.weight: Font.DemiBold
        }

        T {
            width: parent.width
            text: t.note
            color: t.on ? Theme.bg : Theme.muted
            font.pixelSize: 11
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: t.available
        onClicked: t.clicked()
    }

    Rectangle {
        visible: t.hasMore
        anchors.right: parent.right
        width: 28
        height: parent.height
        radius: t.radius
        color: arrow.containsMouse ? "#30ffffff" : "transparent"

        T {
            anchors.centerIn: parent
            text: ""
            color: t.on ? Theme.bg : Theme.muted
            font.pixelSize: 11
        }

        MouseArea {
            id: arrow
            anchors.fill: parent
            hoverEnabled: true
            onClicked: t.more()
        }
    }
}
