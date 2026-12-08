import QtQuick
import Quickshell
import QtQuick.Controls

Column {
    id: p
    width: parent.width
    spacing: 8

    property int month: clock.date.getMonth()
    property int year: clock.date.getFullYear()
    readonly property var loc: Qt.locale("en_GB")

    function shift(n) {
        const d = new Date(year, month + n, 1)
        month = d.getMonth()
        year = d.getFullYear()
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    T {
        text: Qt.formatDateTime(clock.date, Cfg.h24 ? "HH:mm:ss" : "hh:mm:ss AP")
        font.pixelSize: 24
        font.bold: true
    }

    T {
        text: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
        color: Theme.muted
        font.pixelSize: 11
    }

    Item {
        width: parent.width
        height: 22

        T {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: ""
            color: Theme.accent
            font.pixelSize: 16

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                onClicked: p.shift(-1)
            }
        }

        T {
            anchors.centerIn: parent
            text: p.loc.monthName(p.month) + " " + p.year
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    p.month = clock.date.getMonth()
                    p.year = clock.date.getFullYear()
                }
            }
        }

        T {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: ""
            color: Theme.accent
            font.pixelSize: 16

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                onClicked: p.shift(1)
            }
        }
    }

    DayOfWeekRow {
        locale: p.loc
        spacing: 0
        delegate: T {
            required property var model
            width: 44
            horizontalAlignment: Text.AlignHCenter
            text: model.shortName
            color: Theme.muted
            font.pixelSize: 11
        }
    }

    MonthGrid {
        id: grid
        month: p.month
        year: p.year
        locale: p.loc
        spacing: 0
        delegate: Item {
            required property var model
            implicitWidth: 44
            implicitHeight: 28

            Rectangle {
                anchors.centerIn: parent
                width: 28
                height: 22
                radius: 7
                color: parent.model.today ? Theme.accent : "transparent"
            }

            T {
                anchors.centerIn: parent
                text: parent.model.day
                color: parent.model.today ? Theme.bg : (parent.model.month === grid.month ? Theme.fg : "#3f3b57")
            }
        }
    }
}
