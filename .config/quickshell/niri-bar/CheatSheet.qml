import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win
    property string output
    readonly property bool shown: Sys.sheet !== "" && Sys.sheet === output
    visible: shown || dim.opacity > 0.01
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property var columns: [
        [
            { title: "Apps", keys: [["Meta+Enter", "Terminal"], ["Meta+E", "Files"], ["Meta+W", "Firefox"], ["Meta+B", "Chromium"], ["Meta+I", "System settings"], ["Ctrl+Shift+Esc", "Task monitor"]] },
            { title: "Shell", keys: [["Meta+Space", "App launcher"], ["Meta+A", "Quick toggles"], ["Meta+V", "Clipboard"], ["Meta+N", "Notifications"], ["Meta+M", "Music"], ["Meta+,", "Settings"], ["Meta+Ctrl+W", "Wallpaper"], ["Meta+Ctrl+B", "Edit bar"], ["Meta+Shift+W", "Move widgets"], ["Meta+F1", "This sheet"]] }
        ],
        [
            { title: "Windows", keys: [["Meta+Q", "Close"], ["Alt+Tab", "Previous window"], ["Meta+Arrows", "Focus"], ["Meta+Shift+Arrows", "Move"], ["Meta+Alt+Arrows", "Resize"], ["Meta+Ctrl+Left/Right", "Stack or unstack"], ["Meta+D", "Maximize"], ["Meta+F", "Fullscreen"], ["Meta+Ctrl+F", "Float"], ["Meta+Tab", "Next width"]] },
            { title: "Workspaces", keys: [["Meta+1…6", "Go to workspace"], ["Meta+Alt+1…6", "Send window there"], ["Meta+PgUp/PgDn", "Previous or next"], ["Meta+G", "Overview"]] }
        ],
        [
            { title: "Capture", keys: [["Print", "Screenshot area"], ["Ctrl+Print", "Screenshot screen"], ["Meta+R", "Record"], ["Meta+Shift+R", "Record area"]] },
            { title: "Sound and input", keys: [["Meta+Shift+P", "Play or pause"], ["Meta+Shift+N / B", "Next or previous"], ["Meta+Alt+M", "Mute microphone"], ["Ctrl+Space", "Keyboard layout"], ["Meta+Shift+D", "Do not disturb"]] },
            { title: "Session", keys: [["Meta+L", "Lock"], ["Meta+Shift+L", "Sleep"], ["Meta+Shift+E", "Log out"]] }
        ],
        [
            { title: "Terminal", keys: [["Meta+^", "Drop-down terminal"], ["→", "Accept suggestion"], ["Ctrl+R", "Search history"], ["Ctrl+T", "Find file"], ["Alt+C", "Go to folder"], ["Alt+S", "Add sudo"], ["Ctrl+Shift+G", "Copy last output"], ["Ctrl+Shift+Z / X", "Jump between commands"], ["Ctrl+Shift+O", "Open a link"], ["Ctrl+F", "Search the window"]] },
            { title: "Commands", keys: [["z name", "Jump to folder"], ["ll / lt", "List or tree"], ["y", "File manager"], ["lg", "Git screen"], ["gst / gd / gl", "Status, diff, log"], ["ga / gcm / gp", "Add, commit, push"], ["gb", "Switch branch"], ["x archive", "Unpack and enter"], ["fif text", "Search inside files"], ["pkg / fk", "Install, kill"], ["up", "Update system"]] }
        ]
    ]

    Rectangle {
        id: dim
        anchors.fill: parent
        color: "#b3000000"
        opacity: win.shown ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 180 }
        }

        FocusScope {
            anchors.fill: parent
            focus: true
            Keys.onPressed: Sys.sheet = ""

            MouseArea {
                anchors.fill: parent
                onClicked: Sys.sheet = ""
            }

            Rectangle {
                anchors.centerIn: parent
                width: cols.implicitWidth + 56
                height: cols.implicitHeight + 56
                radius: 16
                color: Theme.bg
                border.color: Theme.line
                scale: Math.min(1, (win.width - 40) / width, (win.height - 40) / height)

                Row {
                    id: cols
                    anchors.centerIn: parent
                    spacing: 40

                    Repeater {
                        model: win.columns

                        Column {
                            id: column
                            required property var modelData
                            width: 300
                            spacing: 22

                            Repeater {
                                model: column.modelData

                                Column {
                                    id: group
                                    required property var modelData
                                    width: parent.width
                                    spacing: 5

                                    T {
                                        text: group.modelData.title
                                        color: Theme.accent
                                        font.pixelSize: 14
                                        font.weight: Font.DemiBold
                                        bottomPadding: 4
                                    }

                                    Repeater {
                                        model: group.modelData.keys

                                        Item {
                                            id: key
                                            required property var modelData
                                            width: parent.width
                                            height: 20

                                            T {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: key.modelData[1]
                                                color: Theme.muted
                                            }

                                            T {
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: key.modelData[0]
                                                font.weight: Font.Medium
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
