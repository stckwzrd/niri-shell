import Quickshell
import QtQuick

Item {
    id: v
    implicitHeight: col.implicitHeight
    focus: true
    Keys.onEscapePressed: Sys.editor = ""

    readonly property int side: 92
    readonly property var mods: ({
        ws: ["\uf009", "Workspaces"], rec: ["\uf111", "Recording"], media: ["\uf001", "Player"],
        cpu: ["\uf2db", "Processor"], ram: ["\uefc5", "Memory"], disk: ["\uf0a0", "Disk"],
        vol: ["\uf028", "Volume"], mic: ["\uf130", "Microphone"], bri: ["\uf185", "Brightness"],
        net: ["\uf1eb", "Network"], bt: ["\uf293", "Bluetooth"], bat: ["\uf240", "Battery"],
        tray: ["\uf2d2", "Tray"], lang: ["\uf11c", "Keyboard"], clip: ["\uf328", "Clipboard"],
        notif: ["\uf0f3", "Notifications"], set: ["\uf013", "Settings"], clock: ["\uf017", "Clock"],
        launch: ["\uf002", "Apps"], power: ["\uf011", "Power"], lock: ["\uf023", "Lock"],
        wall: ["\uf03e", "Wallpaper"], shot: ["\uf030", "Screenshot"], record: ["\uf03d", "Record"],
        sep: ["\uf142", "Divider"], quick: ["\uf1de", "Toggles"]
    })
    readonly property var pool: Object.keys(mods)
        .concat(Cfg.barButtons.map(b => b.id))
        .filter(id => id === "sep" || !Cfg.barL.includes(id) && !Cfg.barC.includes(id) && !Cfg.barR.includes(id))

    property var dragged: null
    property var over: null
    property string icon: "\uf120"

    function custom(id) {
        return Cfg.barButtons.find(b => b.id === id)
    }

    function glyph(id) {
        const b = custom(id)
        return b ? b.icon : mods[id] ? mods[id][0] : ""
    }

    function title(id) {
        const b = custom(id)
        return b ? (b.label || b.cmd).slice(0, 24) : mods[id] ? mods[id][1] : id
    }

    function place(from, i, to, j) {
        const id = from ? Cfg[from][i] : pool[i]
        if (from) {
            const a = Array.from(Cfg[from])
            a.splice(i, 1)
            Cfg[from] = a
            if (from === to && j > i)
                j--
        }
        if (to) {
            const a = Array.from(Cfg[to])
            a.splice(j, 0, id)
            Cfg[to] = a
        }
    }

    function remove(from, i) {
        if (from) {
            place(from, i, "", 0)
            return
        }
        const id = pool[i]
        Cfg.barButtons = Cfg.barButtons.filter(b => b.id !== id)
    }

    function laneAt(p) {
        for (let i = 0; i < lanes.count; i++) {
            const l = lanes.itemAt(i)
            const q = l.mapFromItem(v, p.x, p.y)
            if (q.x >= 0 && q.y >= 0 && q.x <= l.width && q.y <= l.height)
                return l
        }
        return null
    }

    function add() {
        if (!cmd.text.trim())
            return
        const id = "c" + Date.now()
        Cfg.barButtons = Array.from(Cfg.barButtons).concat([{ id: id, icon: icon, label: label.text.trim(), cmd: cmd.text.trim() }])
        Cfg.barR = [id].concat(Array.from(Cfg.barR))
        label.text = ""
        cmd.text = ""
    }

    function reset() {
        Cfg.barL = ["ws"]
        Cfg.barC = []
        Cfg.barR = ["rec", "media", "cpu", "ram", "disk", "sep", "vol", "mic", "bri", "sep", "net", "bt", "bat", "sep", "tray", "lang", "clip", "notif", "quick", "set", "sep", "clock"]
        Cfg.barBottom = false
        Cfg.barFloat = false
        Cfg.barScale = 1.1
        Cfg.barGap = 14
        Cfg.barOpacity = 1
    }

    Column {
        id: col
        width: parent.width
        spacing: 8

        T {
            text: "Customize bar"
            font.family: Theme.ui
            font.pixelSize: 20
            font.weight: Font.DemiBold
        }

        T {
            text: "Drag to reorder. Click an unused item to put it on the bar."
            color: Theme.muted
            font.family: Theme.ui
            font.pixelSize: 12
            bottomPadding: 8
        }

        Repeater {
            id: lanes
            model: [
                { key: "barL", label: "Left" },
                { key: "barC", label: "Center" },
                { key: "barR", label: "Right" },
                { key: "", label: "Unused" }
            ]

            Item {
                id: lane
                required property var modelData
                readonly property string key: modelData.key

                function indexAt(p) {
                    const q = flow.mapFromItem(v, p.x, p.y)
                    let n = 0
                    for (let i = 0; i < chips.count; i++) {
                        const c = chips.itemAt(i)
                        if (q.y > c.y + c.height || q.y >= c.y && q.x > c.x + c.width / 2)
                            n = i + 1
                    }
                    return n
                }

                width: col.width
                height: flow.height + 12

                T {
                    y: 12
                    text: lane.modelData.label
                    color: Theme.muted
                    font.family: Theme.ui
                    font.pixelSize: 12
                }

                Rectangle {
                    x: v.side
                    width: parent.width - v.side
                    height: parent.height
                    radius: 8
                    color: lane.key ? Theme.card : "transparent"
                    border.color: v.over === lane ? Theme.accent : lane.key ? "transparent" : Theme.line
                }

                T {
                    x: v.side + 12
                    anchors.verticalCenter: parent.verticalCenter
                    visible: chips.count === 0
                    text: "Drop items here"
                    color: Theme.dim
                    font.family: Theme.ui
                    font.pixelSize: 12
                }

                Flow {
                    id: flow
                    x: v.side + 6
                    y: 6
                    width: parent.width - v.side - 12
                    height: Math.max(28, implicitHeight)
                    spacing: 6

                    Repeater {
                        id: chips
                        model: lane.key ? Cfg[lane.key] : v.pool

                        Rectangle {
                            id: chip
                            required property string modelData
                            required property int index
                            readonly property bool removable: lane.key !== "" || v.custom(modelData) !== undefined
                            width: parts.implicitWidth + (removable ? 30 : 20)
                            height: 28
                            radius: 6
                            color: hov.hovered ? Theme.line : lane.key ? Theme.bg : Theme.card
                            opacity: v.dragged === chip ? 0.35 : 1

                            HoverHandler {
                                id: hov
                                cursorShape: v.dragged ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                            }

                            MouseArea {
                                property point start
                                anchors.fill: parent
                                preventStealing: true
                                onPressed: m => start = Qt.point(m.x, m.y)
                                onPositionChanged: m => {
                                    if (!v.dragged && Math.abs(m.x - start.x) + Math.abs(m.y - start.y) < 6)
                                        return
                                    v.dragged = chip
                                    const p = mapToItem(v, m.x, m.y)
                                    ghost.x = p.x - ghost.width / 2
                                    ghost.y = p.y - ghost.height / 2
                                    v.over = v.laneAt(p)
                                }
                                onReleased: m => {
                                    if (v.dragged) {
                                        if (v.over)
                                            Qt.callLater(v.place, lane.key, chip.index, v.over.key, v.over.indexAt(mapToItem(v, m.x, m.y)))
                                        v.dragged = null
                                        v.over = null
                                    } else if (!lane.key) {
                                        Qt.callLater(v.place, "", chip.index, "barR", 0)
                                    }
                                }
                            }

                            Row {
                                id: parts
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 7

                                T {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: v.glyph(chip.modelData)
                                    color: Theme.muted
                                    font.pixelSize: 12
                                }

                                T {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: v.title(chip.modelData)
                                    font.family: Theme.ui
                                    font.pixelSize: 12
                                }
                            }

                            T {
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                visible: chip.removable && hov.hovered
                                text: "\uf00d"
                                color: Theme.muted

                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Qt.callLater(v.remove, lane.key, chip.index)
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 17
            color: "transparent"

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 1
                color: Theme.line
            }
        }

        Row {
            spacing: 6

            T {
                width: v.side - 6
                anchors.verticalCenter: parent.verticalCenter
                text: "Position"
                color: Theme.muted
                font.family: Theme.ui
                font.pixelSize: 12
            }

            Btn {
                text: "Top"
                font.family: Theme.ui
                on: !Cfg.barBottom
                onClicked: Cfg.barBottom = false
            }

            Btn {
                text: "Bottom"
                font.family: Theme.ui
                on: Cfg.barBottom
                onClicked: Cfg.barBottom = true
            }

            Item {
                width: 12
                height: 1
            }

            Btn {
                text: "Floating"
                font.family: Theme.ui
                on: Cfg.barFloat
                onClicked: Cfg.barFloat = !Cfg.barFloat
            }
        }

        Repeater {
            model: [
                { label: "Size", key: "barScale", from: 0.9, to: 1.5, step: 0.05 },
                { label: "Spacing", key: "barGap", from: 6, to: 30, step: 1 },
                { label: "Opacity", key: "barOpacity", from: 0.3, to: 1, step: 0.05 }
            ]

            Item {
                id: setting
                required property var modelData
                width: col.width
                height: 22

                T {
                    anchors.verticalCenter: parent.verticalCenter
                    text: setting.modelData.label
                    color: Theme.muted
                    font.family: Theme.ui
                    font.pixelSize: 12
                }

                Slider {
                    x: v.side
                    width: parent.width - v.side - 56
                    anchors.verticalCenter: parent.verticalCenter
                    from: setting.modelData.from
                    to: setting.modelData.to
                    value: Cfg[setting.modelData.key]
                    onMoved: n => Cfg[setting.modelData.key] = Math.round(n / setting.modelData.step) * setting.modelData.step
                }

                T {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: setting.modelData.key === "barGap" ? Cfg.barGap + " px" : Math.round(Cfg[setting.modelData.key] * 100) + "%"
                    font.family: Theme.ui
                    font.pixelSize: 12
                    font.features: ({ tnum: 1 })
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 17
            color: "transparent"

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 1
                color: Theme.line
            }
        }

        Item {
            width: parent.width
            height: icons.height

            T {
                anchors.verticalCenter: parent.verticalCenter
                text: "Own button"
                color: Theme.muted
                font.family: Theme.ui
                font.pixelSize: 12
            }

            Row {
                id: icons
                x: v.side
                spacing: 6

                Repeater {
                    model: ["\uf120", "\uf269", "\uf07b", "\uf001", "\uf11b", "\uf121", "\uf0e0", "\uf0ac", "\uf013", "\uf005", "\uf135", "\uf2c6"]

                    Btn {
                        required property string modelData
                        text: modelData
                        on: v.icon === modelData
                        onClicked: v.icon = modelData
                    }
                }
            }
        }

        Row {
            x: v.side
            spacing: 6

            Rectangle {
                width: 140
                height: 30
                radius: 6
                color: Theme.card
                border.color: label.activeFocus ? Theme.accent : "transparent"

                TextInput {
                    id: label
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true
                    selectByMouse: true
                    color: Theme.fg
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.bg
                    font.family: Theme.ui
                    font.pixelSize: 12
                    KeyNavigation.tab: cmd
                    onAccepted: v.add()
                }

                T {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !label.text
                    text: "Name (optional)"
                    color: Theme.dim
                    font.family: Theme.ui
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: col.width - v.side - 140 - 12 - addBtn.width
                height: 30
                radius: 6
                color: Theme.card
                border.color: cmd.activeFocus ? Theme.accent : "transparent"

                TextInput {
                    id: cmd
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true
                    selectByMouse: true
                    color: Theme.fg
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.bg
                    font.family: Theme.font
                    font.pixelSize: 11
                    KeyNavigation.tab: label
                    onAccepted: v.add()
                }

                T {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !cmd.text
                    text: "Command, for example firefox youtube.com"
                    color: Theme.dim
                    font.family: Theme.ui
                    font.pixelSize: 12
                }
            }

            Btn {
                id: addBtn
                text: "Add button"
                font.family: Theme.ui
                implicitHeight: 30
                opacity: cmd.text.trim() ? 1 : 0.45
                onClicked: v.add()
            }
        }

        Item {
            width: parent.width
            height: 44

            Btn {
                anchors.bottom: parent.bottom
                text: "Reset layout"
                font.family: Theme.ui
                confirm: true
                onClicked: v.reset()
            }

            Btn {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                text: "Done"
                font.family: Theme.ui
                on: true
                onClicked: Sys.editor = ""
            }
        }
    }

    Rectangle {
        id: ghost
        visible: v.dragged !== null
        width: ghostText.implicitWidth + 20
        height: 28
        radius: 6
        color: Theme.accent

        T {
            id: ghostText
            anchors.centerIn: parent
            text: v.dragged ? v.title(v.dragged.modelData) : ""
            color: Theme.bg
            font.family: Theme.ui
            font.pixelSize: 12
        }
    }
}
