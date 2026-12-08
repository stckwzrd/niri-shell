import QtQuick

Item {
    id: w
    required property string wid
    property real defX: 60
    property real defY: 70
    default property alias data: card.data
    readonly property bool on: Wid.get(wid, "on", true)

    visible: on || opacity > 0.01
    opacity: on ? 1 : 0
    scale: on ? 1 : 0.92

    Behavior on opacity {
        NumberAnimation { duration: 260 }
    }

    Behavior on scale {
        NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
    }

    function place(v, min, max) {
        return Math.max(min, Math.min(Math.floor(max / Wid.grid) * Wid.grid, Wid.snap(v)))
    }

    Binding {
        target: w
        property: "x"
        value: Wid.snap(Wid.get(w.wid, "x", w.defX))
        when: !drag.active
        restoreMode: Binding.RestoreNone
    }

    Binding {
        target: w
        property: "y"
        value: Wid.snap(Wid.get(w.wid, "y", w.defY))
        when: !drag.active
        restoreMode: Binding.RestoreNone
    }

    Behavior on x {
        enabled: drag.active
        NumberAnimation { duration: 80; easing.type: Easing.OutCubic }
    }

    Behavior on y {
        enabled: drag.active
        NumberAnimation { duration: 80; easing.type: Easing.OutCubic }
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 14
        color: "#d90d0b14"
        border.color: Theme.line
    }

    Rectangle {
        z: 10
        anchors.fill: parent
        radius: 14
        color: "#228b7bd8"
        border.color: Theme.accent
        border.width: 2
        opacity: Wid.edit ? 1 : 0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation { duration: 180 }
        }

        T {
            anchors.centerIn: parent
            text: "  " + w.wid
            color: Theme.fg
            font.pixelSize: 14
        }

        DragHandler {
            id: drag
            property real fromX: 0
            property real fromY: 0
            property real toX: 0
            property real toY: 0
            target: null
            enabled: Wid.edit
            onActiveChanged: {
                if (active) {
                    fromX = toX = w.x
                    fromY = toY = w.y
                } else {
                    Wid.set(w.wid, { x: toX, y: toY })
                }
            }
            onCentroidChanged: {
                if (!active)
                    return
                toX = w.place(fromX + centroid.scenePosition.x - centroid.scenePressPosition.x, 0, w.parent.width - w.width)
                toY = w.place(fromY + centroid.scenePosition.y - centroid.scenePressPosition.y, 2 * Wid.grid, w.parent.height - w.height)
                w.x = toX
                w.y = toY
            }
        }
    }
}
