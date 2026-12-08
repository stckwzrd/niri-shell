import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "#05040a"
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "niri-bar-desktop"
    mask: Region {
        Region { item: clock.visible ? clock : null }
        Region { item: sys.visible ? sys : null }
        Region { item: net.visible ? net : null }
        Region { item: media.visible ? media : null }
        Region { item: cal.visible ? cal : null }
        Region { item: win.umbra && win.umbra.visible ? win.umbra : null }
        Region { item: win.ai && win.ai.visible ? win.ai : null }
        Region { item: editBar.visible ? editBar : null }
    }

    property string last: Cfg.wallpaper
    property var umbra: null
    property var ai: null

    function extra(file) {
        const c = Qt.createComponent(file)
        return c.status === Component.Ready ? c.createObject(widgets) : null
    }

    Component.onCompleted: {
        umbra = extra("UmbraW.qml")
        ai = extra("AiW.qml")
        Wid.extra = [umbra, ai].filter(w => w).map(w => w.wid)
    }

    Image {
        anchors.fill: parent
        source: "file://" + win.last
        sourceSize: Qt.size(win.width, win.height)
        fillMode: Image.PreserveAspectCrop
    }

    Image {
        id: neu
        anchors.fill: parent
        source: "file://" + Cfg.wallpaper
        sourceSize: Qt.size(win.width, win.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 700 }
        }

        onStatusChanged: if (status === Image.Ready) settle.restart()
    }

    Timer {
        id: settle
        interval: 800
        onTriggered: win.last = Cfg.wallpaper
    }

    Item {
        anchors.fill: parent
        opacity: Wid.edit ? 1 : 0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        Repeater {
            model: Math.floor(win.width / Wid.grid)

            Rectangle {
                required property int index
                x: index * Wid.grid
                width: 1
                height: parent.height
                color: index % 5 === 0 ? "#40ffffff" : "#1affffff"
            }
        }

        Repeater {
            model: Math.floor(win.height / Wid.grid)

            Rectangle {
                required property int index
                y: index * Wid.grid
                width: parent.width
                height: 1
                color: index % 5 === 0 ? "#40ffffff" : "#1affffff"
            }
        }
    }

    ClockW { id: clock }
    SysW { id: sys }
    NetW { id: net }
    MediaW { id: media }
    CalW { id: cal }

    Item {
        id: widgets
        anchors.fill: parent
    }

    Rectangle {
        id: editBar
        anchors.horizontalCenter: parent.horizontalCenter
        y: Wid.edit ? 50 : 20
        width: bar.implicitWidth + 28
        height: 40
        radius: 20
        color: Theme.bg
        border.color: Theme.accent
        opacity: Wid.edit ? 1 : 0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        Behavior on y {
            NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
        }

        Row {
            id: bar
            anchors.centerIn: parent
            spacing: 10

            T {
                anchors.verticalCenter: parent.verticalCenter
                text: "drag widgets, they snap to the grid"
                color: Theme.muted
            }

            Btn {
                text: "reset"
                confirm: true
                onClicked: Wid.reset()
            }

            Btn {
                text: "done"
                on: true
                onClicked: Wid.edit = false
            }
        }
    }
}
