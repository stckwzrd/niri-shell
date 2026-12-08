import QtQuick
import Quickshell

Column {
    id: p
    width: parent.width
    spacing: 10
    focus: true

    Keys.onReturnPressed: Rec.on ? Rec.stop() : Rec.start("screen")
    Keys.onPressed: e => {
        if (e.key === Qt.Key_R && !Rec.on) {
            Rec.start("region")
            e.accepted = true
        }
    }

    T {
        text: "Screen recorder"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    T {
        visible: Rec.on
        text: "  " + Rec.time
        color: Theme.warn
        font.pixelSize: 26
    }

    Btn {
        visible: Rec.on
        width: parent.width
        icon: ""
        text: "stop recording"
        onClicked: Rec.stop()
    }

    Row {
        visible: !Rec.on
        spacing: 6

        Btn {
            icon: ""
            text: "screen"
            on: true
            onClicked: Rec.start("screen")
        }

        Btn {
            icon: ""
            text: "region"
            onClicked: Rec.start("region")
        }
    }

    Row {
        visible: !Rec.on
        spacing: 6

        Btn {
            icon: ""
            text: "system audio"
            on: Cfg.recAudio
            onClicked: Cfg.recAudio = !Cfg.recAudio
        }

        Btn {
            icon: ""
            text: "mic"
            on: Cfg.recMic
            onClicked: Cfg.recMic = !Cfg.recMic
        }
    }

    Btn {
        icon: ""
        text: "recordings folder"
        onClicked: {
            Sys.panel = ""
            Quickshell.execDetached(["xdg-open", Quickshell.env("HOME") + "/Videos/Screencasts"])
        }
    }

    T {
        width: parent.width
        text: "Enter: screen / stop   r: region"
        color: Theme.muted
        font.pixelSize: 11
    }
}
