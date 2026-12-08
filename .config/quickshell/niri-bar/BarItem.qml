import QtQuick

Item {
    id: it
    property string icon
    property string text
    property string tip
    property color iconColor: Theme.muted
    signal clicked
    signal scrolled(int dir)

    implicitWidth: row.implicitWidth
    implicitHeight: Math.round(30 * Theme.s)

    BarTip {
        text: it.tip
    }

    HoverHandler {
        id: hov
    }

    Rectangle {
        anchors.centerIn: parent
        width: parent.width + 12
        height: Math.round(24 * Theme.s)
        radius: 6
        color: Theme.line
        opacity: ma.pressed ? 1 : hov.hovered ? 0.6 : 0

        Behavior on opacity {
            NumberAnimation { duration: 120 }
        }
    }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        T {
            anchors.verticalCenter: parent.verticalCenter
            visible: it.icon !== ""
            text: it.icon
            color: it.iconColor
            font.pixelSize: 12 * Theme.s

            Behavior on color {
                ColorAnimation { duration: 180 }
            }
        }

        T {
            anchors.verticalCenter: parent.verticalCenter
            visible: it.text !== ""
            text: it.text
            font.family: Theme.ui
            font.pixelSize: 11.5 * Theme.s
            font.weight: Font.Medium
            font.features: ({ tnum: 1 })
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        anchors.margins: -4
        onClicked: it.clicked()
        onWheel: w => it.scrolled(w.angleDelta.y > 0 ? 1 : -1)
    }
}
