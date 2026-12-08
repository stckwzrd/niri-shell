import QtQuick

Item {
    id: m
    property string label
    property string text
    property real value: 0
    property color color: Theme.accent

    implicitHeight: 28

    T {
        text: m.label
        color: Theme.muted
        font.pixelSize: 11
    }

    T {
        anchors.right: parent.right
        text: m.text
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 3
        radius: 1
        color: Theme.line

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, m.value / 100))
            height: parent.height
            radius: 1
            color: m.color
        }
    }
}
