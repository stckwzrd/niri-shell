import QtQuick
import Qt.labs.folderlistmodel
import Quickshell

Column {
    id: p
    width: parent.width
    spacing: 8

    T {
        text: "Accent"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Row {
        spacing: 8

        Repeater {
            model: ["#8b7bd8", "#e06c75", "#98c379", "#61afef", "#e5c07b", "#56b6c2", "#ffffff"]

            Rectangle {
                required property string modelData
                width: 22
                height: 22
                radius: 11
                color: modelData
                border.width: Cfg.accent === modelData ? 2 : 0
                border.color: Theme.fg

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        Cfg.autoAccent = false
                        Cfg.accent = parent.modelData
                    }
                }
            }
        }

        Btn {
            implicitHeight: 22
            text: "auto"
            on: Cfg.autoAccent
            onClicked: Cfg.autoAccent = !Cfg.autoAccent
        }
    }

    T {
        text: "Bar"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Btn {
        text: "edit bar"
        icon: "\uf044"
        onClicked: {
            Sys.editor = Sys.panelOut
            Sys.panel = ""
        }
    }

    Row {
        spacing: 6

        Btn {
            text: Cfg.h24 ? "24 h" : "12 h"
            icon: ""
            onClicked: Cfg.h24 = !Cfg.h24
        }

        Btn {
            text: "volume popup"
            icon: ""
            on: Cfg.osd
            onClicked: Cfg.osd = !Cfg.osd
        }

        Btn {
            text: "do not disturb"
            icon: ""
            on: Cfg.dnd
            onClicked: Cfg.dnd = !Cfg.dnd
        }
    }

    Item {
        width: parent.width
        height: 14

        T {
            text: "Notification time"
            color: Theme.muted
            font.weight: Font.DemiBold
        }

        T {
            anchors.right: parent.right
            text: Cfg.toastSecs + " s"
        }
    }

    Slider {
        width: parent.width
        from: 2
        to: 20
        value: Cfg.toastSecs
        onMoved: v => Cfg.toastSecs = Math.round(v)
    }

    T {
        text: "Widgets"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Flow {
        width: parent.width
        spacing: 6

        Repeater {
            model: ["clock", "sys", "net", "media", "cal"].concat(Wid.extra)

            Btn {
                required property string modelData
                text: modelData
                on: Wid.get(modelData, "on", true)
                onClicked: Wid.set(modelData, { on: !Wid.get(modelData, "on", true) })
            }
        }

        Btn {
            text: "move"
            icon: "\uf0b2"
            onClicked: {
                Wid.edit = true
                Sys.panel = ""
            }
        }
    }

    T {
        text: "Power"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Row {
        spacing: 6

        Btn {
            text: "caffeine"
            icon: "\uf0f4"
            on: Cfg.caffeine
            onClicked: Cfg.caffeine = !Cfg.caffeine
        }
    }

    Item {
        width: parent.width
        height: 14

        T {
            text: "Screen off after"
            color: Theme.muted
            font.weight: Font.DemiBold
        }

        T {
            anchors.right: parent.right
            text: Cfg.idleMin ? Cfg.idleMin + " min" : "never"
        }
    }

    Slider {
        width: parent.width
        from: 0
        to: 30
        value: Cfg.idleMin
        onMoved: v => Cfg.idleMin = Math.round(v)
    }

    Item {
        width: parent.width
        height: 14

        T {
            text: "Lock after"
            color: Theme.muted
            font.weight: Font.DemiBold
        }

        T {
            anchors.right: parent.right
            text: Cfg.lockMin ? Cfg.lockMin + " min" : "never"
        }
    }

    Slider {
        width: parent.width
        from: 0
        to: 60
        value: Cfg.lockMin
        onMoved: v => Cfg.lockMin = Math.round(v)
    }

    T {
        text: "Wallpaper"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Flickable {
        width: parent.width
        height: 150
        contentHeight: grid.height
        clip: true

        Flow {
            id: grid
            width: parent.width
            spacing: 6

            Repeater {
                model: FolderListModel {
                    folder: "file://" + Quickshell.env("HOME") + "/Pictures/Wallpapers"
                    nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
                    showDirs: false
                }

                Rectangle {
                    required property string filePath
                    width: 96
                    height: 54
                    radius: 7
                    color: Theme.card
                    border.width: Cfg.wallpaper === filePath ? 2 : 0
                    border.color: Theme.accent

                    Image {
                        anchors.fill: parent
                        anchors.margins: 2
                        source: "file://" + parent.filePath
                        sourceSize.width: 96
                        sourceSize.height: 54
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: Cfg.wallpaper = parent.filePath
                    }
                }
            }
        }
    }
}
