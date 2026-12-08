import QtQuick

Rectangle {
    id: b
    property string text
    property string icon
    property bool on: false
    property bool confirm: false
    property bool armed: false
    property alias font: word.font
    signal clicked

    implicitWidth: lbl.implicitWidth + 22
    implicitHeight: 28
    radius: 7
    color: armed ? Theme.warn : on ? Theme.accent : hov.hovered ? Theme.line : Theme.card
    scale: ma.pressed ? 0.94 : 1

    Behavior on color {
        ColorAnimation { duration: 120 }
    }

    Behavior on scale {
        NumberAnimation { duration: 80 }
    }

    HoverHandler {
        id: hov
    }

    Row {
        id: lbl
        anchors.centerIn: parent
        spacing: 7

        T {
            anchors.verticalCenter: parent.verticalCenter
            visible: b.icon !== "" && !b.armed
            text: b.icon
            color: b.on ? Theme.bg : Theme.muted
        }

        T {
            id: word
            anchors.verticalCenter: parent.verticalCenter
            text: b.armed ? "Sure?" : b.text.charAt(0).toUpperCase() + b.text.slice(1)
            color: b.on || b.armed ? Theme.bg : Theme.fg
        }
    }

    Timer {
        id: t
        interval: 3000
        onTriggered: b.armed = false
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        onClicked: {
            if (b.confirm && !b.armed) {
                b.armed = true
                t.restart()
            } else {
                b.armed = false
                b.clicked()
            }
        }
    }
}
