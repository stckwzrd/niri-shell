import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Bluetooth
import Quickshell.Services.SystemTray
import QtQuick

ShellRoot {
    id: root

    property bool ready: false
    readonly property string accent: Cfg.accent
    onAccentChanged: Quickshell.execDetached(["sh", Quickshell.shellDir + "/helpers/term-colors.sh", accent])
    Component.onCompleted: DesktopEntries.applications.values
    property string osdIcon: ""
    property int osdVal: 0
    property int briNow: 100

    function showOsd(icon, val) {
        if (!ready || !Cfg.osd || Sys.panel === "vol")
            return
        osdIcon = icon
        osdVal = val
        osdTimer.restart()
    }

    function setVol(audio, d) {
        if (audio)
            audio.volume = Math.max(0, Math.min(1, audio.volume + d * 0.05))
    }

    function bri(d) {
        briNow = Math.max(1, Math.min(100, briNow + d))
        Quickshell.execDetached(["brightnessctl", "set", briNow + "%"])
        showOsd("", briNow)
    }

    Timer {
        interval: 3000
        running: true
        onTriggered: {
            root.briNow = Sys.bri
            root.ready = true
        }
    }

    Timer {
        id: osdTimer
        interval: 1400
    }

    Connections {
        target: Sys

        function onBriChanged() {
            root.briNow = Sys.bri
        }

        function onVolChanged() {
            root.showOsd(Sys.volMuted ? "" : "", Sys.vol)
        }

        function onVolMutedChanged() {
            root.showOsd(Sys.volMuted ? "" : "", Sys.vol)
        }

        function onMicMutedChanged() {
            root.showOsd(Sys.micMuted ? "" : "", Sys.mic)
        }
    }

    IpcHandler {
        target: "panel"

        function toggle(name: string): void {
            Sys.toggle(name, Sys.focusedOutput || Quickshell.screens[0].name)
        }
    }

    IpcHandler {
        target: "bar"

        function edit(): void {
            Sys.panel = ""
            Sys.editor = Sys.editor ? "" : Sys.focusedOutput || Quickshell.screens[0].name
        }
    }

    IpcHandler {
        target: "dnd"

        function toggle(): void {
            Cfg.dnd = !Cfg.dnd
        }
    }

    IpcHandler {
        target: "osd"

        function bri(d: int): void {
            root.bri(d)
        }
    }

    Variants {
        model: Cfg.idleMin > 0 ? [Cfg.idleMin] : []

        IdleMonitor {
            required property int modelData
            timeout: modelData * 60
            onIsIdleChanged: {
                if (isIdle)
                    Quickshell.execDetached(["niri", "msg", "action", "power-off-monitors"])
            }
        }
    }

    Variants {
        model: Cfg.lockMin > 0 ? [Cfg.lockMin] : []

        IdleMonitor {
            required property int modelData
            timeout: modelData * 60
            onIsIdleChanged: {
                if (isIdle)
                    Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/lock.sh"])
            }
        }
    }

    property int warned: 100

    function checkBattery() {
        if (Sys.chg) {
            warned = 100
            return
        }
        const level = Sys.cap <= 10 ? 10 : Sys.cap <= 20 ? 20 : 100
        if (level < warned) {
            warned = level
            Quickshell.execDetached(["notify-send", "-a", "niri-bar", "-u", "critical", "-i", "battery-caution", "Battery low", Sys.cap + "% left, plug in the charger"])
        }
    }

    Connections {
        target: Sys

        function onCapChanged() {
            Qt.callLater(root.checkBattery)
        }

        function onChgChanged() {
            Qt.callLater(root.checkBattery)
        }
    }

    Cmd {
        id: pickAccent
        args: ["python3", Quickshell.shellDir + "/helpers/accent.py", Cfg.wallpaper]
        onDone: out => {
            if (Cfg.autoAccent && /^#[0-9a-f]{6}$/.test(out.trim()))
                Cfg.accent = out.trim()
        }
        Component.onCompleted: running = Cfg.autoAccent
    }

    Connections {
        target: Cfg

        function onWallpaperChanged() {
            pickAccent.running = Cfg.autoAccent
        }

        function onAutoAccentChanged() {
            pickAccent.running = Cfg.autoAccent
        }
    }

    Variants {
        model: Cfg.night ? [Cfg.nightTemp] : []

        Process {
            required property int modelData
            running: true
            command: ["gammastep", "-m", "wayland", "-O", String(modelData)]
        }
    }

    IpcHandler {
        target: "help"

        function toggle(): void {
            Sys.panel = ""
            Sys.sheet = Sys.sheet ? "" : Sys.focusedOutput || Quickshell.screens[0].name
        }
    }

    IpcHandler {
        target: "wallpaper"

        function toggle(): void {
            Sys.panel = ""
            Sys.picker = Sys.picker ? "" : Sys.focusedOutput || Quickshell.screens[0].name
        }
    }

    IpcHandler {
        target: "record"

        function toggle(): void {
            if (Rec.on)
                Rec.stop()
            else
                Sys.toggle("rec", Sys.focusedOutput || Quickshell.screens[0].name)
        }

        function region(): void {
            if (Rec.on)
                Rec.stop()
            else
                Rec.start("region")
        }
    }

    IpcHandler {
        target: "widgets"

        function edit(): void {
            Wid.edit = !Wid.edit
        }
    }

    Toasts {}

    PanelWindow {
        visible: osdTimer.running || oc.opacity > 0.01
        anchors.bottom: true
        margins.bottom: Cfg.barBottom ? Theme.edge + 20 : 50
        implicitWidth: 240
        implicitHeight: 40
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        WlrLayershell.layer: WlrLayer.Overlay

        Rectangle {
            id: oc
            anchors.fill: parent
            radius: 8
            color: Theme.bg
            border.color: Theme.line
            opacity: osdTimer.running ? 1 : 0
            transform: Translate {
                y: osdTimer.running ? 0 : 10

                Behavior on y {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
            }

            Behavior on opacity {
                NumberAnimation { duration: 180 }
            }

            T {
                id: oi
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                text: root.osdIcon
                color: Theme.accent
                font.pixelSize: 16
            }

            Rectangle {
                x: 44
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 100
                height: 4
                radius: 2
                color: Theme.line

                Rectangle {
                    width: parent.width * root.osdVal / 100
                    height: parent.height
                    radius: 2
                    color: Theme.accent

                    Behavior on width {
                        NumberAnimation { duration: 120 }
                    }
                }
            }

            T {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: root.osdVal + "%"
            }
        }
    }

    Variants {
        model: Quickshell.screens

        Scope {
            id: scope
            required property var modelData

            DesktopLayer {
                screen: scope.modelData
            }

            WallPicker {
                screen: scope.modelData
                output: scope.modelData.name
            }

            IdleInhibitor {
                enabled: Cfg.caffeine
                window: bar
            }

            PanelWindow {
                id: bar
                screen: scope.modelData
                anchors { left: true; right: true; top: !Cfg.barBottom; bottom: Cfg.barBottom }
                margins {
                    top: Cfg.barFloat && !Cfg.barBottom ? 8 : 0
                    bottom: Cfg.barFloat && Cfg.barBottom ? 8 : 0
                    left: Cfg.barFloat ? 8 : 0
                    right: Cfg.barFloat ? 8 : 0
                }
                implicitHeight: Theme.bar
                color: "transparent"

                Rectangle {
                    anchors.fill: parent
                    color: Qt.alpha(Theme.bg, Cfg.barOpacity)
                    radius: Cfg.barFloat ? 10 : 0
                    border.color: Theme.line
                    border.width: Cfg.barFloat ? 1 : 0
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onClicked: Sys.editor = scope.modelData.name
                }

                Row {
                    id: zoneL
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Cfg.barGap

                    Repeater {
                        model: Cfg.barL

                        BarModule {
                            required property string modelData
                            mod: modelData
                            output: scope.modelData.name
                            shell: root
                            win: bar
                        }
                    }
                }

                Row {
                    id: zoneC
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Cfg.barGap

                    Repeater {
                        model: Cfg.barC

                        BarModule {
                            required property string modelData
                            mod: modelData
                            output: scope.modelData.name
                            shell: root
                            win: bar
                        }
                    }
                }

                Row {
                    id: zoneR
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Cfg.barGap

                    Repeater {
                        model: Cfg.barR

                        BarModule {
                            required property string modelData
                            mod: modelData
                            output: scope.modelData.name
                            shell: root
                            win: bar
                        }
                    }
                }
            }

            PanelWindow {
                screen: scope.modelData
                visible: Sys.tipItem !== null && Sys.tipOut === scope.modelData.name && Sys.panel === "" && Sys.editor === ""
                anchors { left: true; right: true; top: !Cfg.barBottom; bottom: Cfg.barBottom }
                margins.top: Cfg.barBottom ? 0 : Theme.edge + 6
                margins.bottom: Cfg.barBottom ? Theme.edge + 6 : 0
                implicitHeight: 30
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                mask: Region {}
                WlrLayershell.layer: WlrLayer.Overlay

                Rectangle {
                    x: Math.max(8, Math.min(parent.width - width - 8, Sys.tipX + (Cfg.barFloat ? 8 : 0) - width / 2))
                    width: Math.min(tipText.implicitWidth + 20, 480)
                    height: 28
                    radius: 6
                    color: Theme.card
                    border.color: Theme.line

                    T {
                        id: tipText
                        x: 10
                        width: parent.width - 20
                        anchors.verticalCenter: parent.verticalCenter
                        text: Sys.tipItem ? Sys.tipItem.text : ""
                        font.family: Theme.ui
                        font.pixelSize: 12
                    }
                }
            }

            CheatSheet {
                screen: scope.modelData
                output: scope.modelData.name
            }

            BarEditor {
                screen: scope.modelData
                output: scope.modelData.name
            }

            PanelWindow {
                id: pop
                screen: scope.modelData
                property string cur: ""
                readonly property bool shown: Sys.panel !== "" && Sys.panelOut === scope.modelData.name
                readonly property var files: ({ vol: "VolPanel", net: "NetPanel", bt: "BtPanel", pow: "PowerPanel", cpu: "CpuPanel", cal: "CalPanel", notif: "NotifPanel", clip: "ClipPanel", set: "SetPanel", launch: "LaunchPanel", media: "MediaPanel", rec: "RecPanel", quick: "QuickPanel" })
                visible: shown || card.opacity > 0.01
                anchors { left: true; right: true; top: true; bottom: true }
                margins.top: Cfg.barBottom ? 0 : Theme.edge
                margins.bottom: Cfg.barBottom ? Theme.edge : 0
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: pop.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                property real at: 100000
                readonly property var panelOf: ({ vol: "vol", mic: "vol", cpu: "cpu", ram: "cpu", disk: "cpu", bri: "pow", bat: "pow", power: "pow", net: "net", bt: "bt", clip: "clip", notif: "notif", set: "set", clock: "cal", launch: "launch", media: "media", rec: "rec", record: "rec", quick: "quick" })

                function locate() {
                    let x = Sys.panelX
                    for (const zone of [zoneL, zoneC, zoneR]) {
                        for (const item of zone.children) {
                            if (x < 0 && item.visible && panelOf[item.mod] === Sys.panel)
                                x = item.mapToItem(null, item.width / 2, 0).x
                        }
                    }
                    return x < 0 ? Sys.panel === "launch" ? scope.modelData.width / 2 : 100000 : x + (Cfg.barFloat ? 8 : 0)
                }

                onShownChanged: {
                    if (shown) {
                        cur = Sys.panel
                        at = locate()
                    }
                }

                Connections {
                    target: Sys

                    function onPanelChanged() {
                        if (pop.shown) {
                            pop.cur = Sys.panel
                            if (!Sys.back)
                                pop.at = pop.locate()
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onClicked: Sys.panel = ""
                }

                FocusScope {
                    x: Math.max(8, Math.min(parent.width - width - 8, pop.at - width / 2))
                    y: 8
                    width: 340
                    height: parent.height - 16
                    focus: true
                    Keys.onEscapePressed: Sys.panel = ""

                    Rectangle {
                        id: card
                        y: Cfg.barBottom ? parent.height - height : 0
                        width: parent.width
                        height: Math.min(loader.item ? loader.item.implicitHeight + loader.y + 12 : 40, parent.height)
                        radius: 12
                        color: Theme.bg
                        border.color: Theme.line
                        clip: true
                        opacity: pop.shown ? 1 : 0

                        MouseArea {
                            anchors.fill: parent
                        }

                        transform: Translate {
                            y: pop.shown ? 0 : Cfg.barBottom ? 12 : -12

                            Behavior on y {
                                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                            }
                        }

                        Behavior on opacity {
                            NumberAnimation { duration: 160 }
                        }

                        Behavior on height {
                            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                        }

                        Btn {
                            visible: Sys.back !== ""
                            x: 12
                            y: 10
                            icon: "\uf053"
                            text: "back"
                            onClicked: Sys.goBack()
                        }

                        Loader {
                            id: loader
                            active: pop.visible
                            focus: true
                            x: 12
                            y: Sys.back ? 48 : 12
                            width: parent.width - 24
                            source: pop.cur ? pop.files[pop.cur] + ".qml" : ""
                            onLoaded: fadeIn.restart()
                        }

                        NumberAnimation {
                            id: fadeIn
                            target: loader.item
                            property: "opacity"
                            from: 0
                            to: 1
                            duration: 180
                        }
                    }
                }
            }
        }
    }
}
