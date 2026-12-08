import QtQuick
import Quickshell

DeskWidget {
    wid: "clock"
    width: 340
    height: 160
    defX: 60
    defY: 70

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    Row {
        x: 22
        y: 14
        spacing: 8

        T {
            text: Qt.formatDateTime(clock.date, Cfg.h24 ? "HH:mm" : "hh:mm")
            font.pixelSize: 72
            font.bold: true
        }

        T {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 14
            text: Qt.formatDateTime(clock.date, "ss")
            color: Theme.accent
            font.pixelSize: 26
        }
    }

    T {
        x: 24
        y: 112
        text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
        color: Theme.muted
        font.pixelSize: 12
    }
}
