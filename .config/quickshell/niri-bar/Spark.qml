import QtQuick

Item {
    id: sp
    property var values: []
    property real maxv: 100
    property color color: Theme.accent
    readonly property real step: width / 40

    Repeater {
        model: 40

        Rectangle {
            required property int index
            readonly property int i: index - 40 + sp.values.length
            visible: i >= 0
            x: index * sp.step
            width: Math.max(1, sp.step - 1)
            height: i >= 0 ? Math.max(2, sp.height * Math.min(1, sp.values[i] / sp.maxv)) : 0
            y: sp.height - height
            radius: 1
            color: sp.color
            opacity: 0.3 + 0.7 * i / Math.max(1, sp.values.length)
        }
    }
}
