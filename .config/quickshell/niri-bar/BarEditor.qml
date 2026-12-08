import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win
    property string output
    readonly property bool shown: Sys.editor !== "" && Sys.editor === output
    visible: shown || dim.opacity > 0.01
    anchors { left: true; right: true; top: true; bottom: true }
    margins.top: Cfg.barBottom ? 0 : Theme.edge
    margins.bottom: Cfg.barBottom ? Theme.edge : 0
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle {
        id: dim
        anchors.fill: parent
        color: "#66000000"
        opacity: win.shown ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Sys.editor = ""
        }

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(800, parent.width - 40)
            height: Math.min(loader.item ? loader.item.implicitHeight + 48 : 400, parent.height - 20)
            radius: 14
            color: Theme.bg
            border.color: Theme.line

            MouseArea {
                anchors.fill: parent
            }

            Loader {
                id: loader
                anchors.fill: parent
                anchors.margins: 24
                active: win.visible
                focus: true
                source: "BarEditView.qml"
            }
        }
    }
}
