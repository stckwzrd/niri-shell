import QtQuick

Column {
    id: r
    property var node
    property string icon: ""
    property string label: node ? (node.properties["application.name"] || node.description || node.nickname || node.name) : ""
    property bool current: true
    readonly property var audio: node ? node.audio : null
    signal pick

    spacing: 4

    Row {
        width: r.width
        spacing: 8

        T {
            id: ic
            text: r.audio && r.audio.muted ? "" : r.icon
            color: r.audio && r.audio.muted ? Theme.dim : Theme.accent
            font.pixelSize: 14

            MouseArea {
                anchors.fill: parent
                onClicked: if (r.audio) r.audio.muted = !r.audio.muted
            }
        }

        T {
            width: r.width - ic.width - pct.width - 16
            text: r.label
            color: r.current ? Theme.fg : Theme.dim

            MouseArea {
                anchors.fill: parent
                onClicked: r.pick()
            }
        }

        T {
            id: pct
            width: 36
            horizontalAlignment: Text.AlignRight
            text: Math.round((r.audio ? r.audio.volume : 0) * 100) + "%"
        }
    }

    Slider {
        width: r.width
        value: (r.audio ? r.audio.volume : 0) * 100
        onMoved: v => {
            if (r.audio)
                r.audio.volume = v / 100
        }
    }
}
