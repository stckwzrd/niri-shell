import QtQuick

Column {
    id: p
    width: parent.width
    spacing: 10

    readonly property var pl: Media.player

    T {
        text: "Media"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Row {
        spacing: 12
        visible: Media.has

        Rectangle {
            width: 84
            height: 84
            radius: 8
            color: Theme.card
            clip: true

            Image {
                anchors.fill: parent
                source: Media.art
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            T {
                anchors.centerIn: parent
                visible: Media.art === ""
                text: ""
                color: Theme.muted
                font.pixelSize: 26
            }
        }

        Column {
            width: p.width - 96
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            T {
                width: parent.width
                text: Media.title || "unknown"
                font.bold: true
                font.pixelSize: 13
            }

            T {
                width: parent.width
                text: Media.artist
                color: Theme.muted
            }

            T {
                width: parent.width
                text: p.pl ? p.pl.identity : ""
                color: Theme.accent
                font.pixelSize: 11
            }
        }
    }

    Slider {
        visible: !!p.pl && p.pl.lengthSupported
        width: parent.width
        to: p.pl ? Math.max(1, p.pl.length) : 1
        value: p.pl ? p.pl.position : 0
        onMoved: v => {
            if (p.pl && p.pl.canSeek)
                p.pl.position = v
        }
    }

    Row {
        visible: Media.has
        spacing: 6

        Btn {
            icon: ""
            text: "prev"
            onClicked: Media.prev()
        }

        Btn {
            icon: Media.playing ? "" : ""
            text: Media.playing ? "pause" : "play"
            on: true
            onClicked: Media.toggle()
        }

        Btn {
            icon: ""
            text: "next"
            onClicked: Media.next()
        }
    }

    Item {
        visible: !!p.pl && p.pl.volumeSupported
        width: parent.width
        height: 14

        T {
            text: "Player volume"
            color: Theme.muted
            font.weight: Font.DemiBold
        }
    }

    Slider {
        visible: !!p.pl && p.pl.volumeSupported
        width: parent.width
        to: 1
        value: p.pl ? p.pl.volume : 0
        onMoved: v => p.pl.volume = v
    }

    T {
        visible: !Media.has
        text: "Nothing is playing"
        color: Theme.muted
    }

    Repeater {
        model: Media.list.filter(x => x !== Media.player)

        T {
            required property var modelData
            width: p.width
            font.family: Theme.ui
            text: "  " + modelData.identity + (modelData.trackTitle ? " — " + modelData.trackTitle : "")
            color: Theme.muted

            MouseArea {
                anchors.fill: parent
                onClicked: modelData.togglePlaying()
            }
        }
    }
}
