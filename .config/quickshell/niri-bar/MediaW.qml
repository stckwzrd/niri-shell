import QtQuick

DeskWidget {
    id: w
    wid: "media"
    width: 380
    height: 140
    defX: parent.width - 440
    defY: 70

    readonly property var p: Media.player

    Rectangle {
        x: 16
        y: 16
        width: 108
        height: 108
        radius: 8
        color: Theme.card
        clip: true

        Image {
            anchors.fill: parent
            source: Media.art
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            opacity: status === Image.Ready ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 300 }
            }
        }

        T {
            anchors.centerIn: parent
            visible: Media.art === ""
            text: ""
            color: Theme.muted
            font.pixelSize: 30
        }
    }

    Column {
        x: 140
        y: 16
        width: parent.width - 156
        spacing: 4

        T {
            width: parent.width
            text: Media.has ? Media.title || "Unknown" : "Nothing playing"
            font.bold: true
            font.pixelSize: 13
        }

        T {
            width: parent.width
            text: Media.artist
            color: Theme.muted
        }

        Slider {
            width: parent.width
            visible: !!w.p && w.p.lengthSupported
            to: w.p ? Math.max(1, w.p.length) : 1
            value: w.p ? w.p.position : 0
            onMoved: v => {
                if (w.p && w.p.canSeek)
                    w.p.position = v
            }
        }

        Row {
            spacing: 18

            Repeater {
                model: [
                    { icon: "", act: 0 },
                    { icon: Media.playing ? "" : "", act: 1 },
                    { icon: "", act: 2 }
                ]

                T {
                    required property var modelData
                    text: modelData.icon
                    color: modelData.act === 1 ? Theme.accent : Theme.fg
                    font.pixelSize: 20
                    scale: ma.pressed ? 0.85 : 1

                    Behavior on scale {
                        NumberAnimation { duration: 80 }
                    }

                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        anchors.margins: -6
                        onClicked: modelData.act === 0 ? Media.prev() : modelData.act === 1 ? Media.toggle() : Media.next()
                    }
                }
            }
        }
    }
}
