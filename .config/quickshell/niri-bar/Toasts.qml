import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    visible: Notifs.toasts.values.length > 0
    anchors { top: true; right: true }
    margins { top: (Cfg.barBottom ? 0 : Theme.edge) + 10; right: 10 }
    implicitWidth: 380
    implicitHeight: screen ? screen.height - Theme.edge - 20 : 600
    mask: Region { item: list }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    Column {
        id: list
        width: parent.width
        spacing: 8

        move: Transition {
            NumberAnimation { properties: "y"; duration: 220; easing.type: Easing.OutCubic }
        }

        Repeater {
            model: Notifs.toasts

            Toast {
                width: list.width
            }
        }
    }
}
