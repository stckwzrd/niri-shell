import QtQuick

Item {
    id: s
    property real value: 0
    property real from: 0
    property real to: 100
    property color color: Theme.accent
    signal moved(real v)
    signal released(real v)
    readonly property real frac: Math.max(0, Math.min(1, (value - from) / (to - from)))

    implicitHeight: 18

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 4
        radius: 2
        color: Theme.line

        Rectangle {
            width: parent.width * s.frac
            height: parent.height
            radius: 2
            color: s.color
        }
    }

    Rectangle {
        x: (s.width - width) * s.frac
        anchors.verticalCenter: parent.verticalCenter
        width: sm.pressed ? 16 : 12
        height: width
        radius: width / 2
        color: Theme.fg

        Behavior on width {
            NumberAnimation { duration: 90 }
        }
    }

    MouseArea {
        id: sm
        anchors.fill: parent
        onPressed: mouse => set(mouse.x)
        onPositionChanged: mouse => set(mouse.x)
        onReleased: s.released(s.value)

        function set(x) {
            s.moved(s.from + (s.to - s.from) * Math.max(0, Math.min(1, x / width)))
        }
    }
}
