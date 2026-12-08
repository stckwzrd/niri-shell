import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win
    property string output
    readonly property bool shown: Sys.picker !== "" && Sys.picker === output
    visible: shown || dim.opacity > 0.01
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle {
        id: dim
        anchors.fill: parent
        color: "#99000000"
        opacity: win.shown ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Sys.picker = ""
        }

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(1180, parent.width - 80)
            height: Math.min(760, parent.height - 100)
            radius: 14
            color: Theme.bg
            border.color: Theme.line
            scale: win.shown ? 1 : 0.94

            Behavior on scale {
                NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
            }

            MouseArea {
                anchors.fill: parent
            }

            Loader {
                anchors.fill: parent
                anchors.margins: 18
                active: win.visible
                focus: true
                source: "WallView.qml"
            }
        }
    }
}
