import QtQuick
import Quickshell

Column {
    id: p
    width: parent.width
    spacing: 8

    readonly property string q: find.text.trim().toLowerCase()
    readonly property var apps: {
        const all = DesktopEntries.applications.values.filter(e => !e.noDisplay)
        if (!q)
            return all.slice().sort((a, b) => a.name.localeCompare(b.name)).slice(0, 40)
        const score = e => {
            const n = e.name.toLowerCase()
            if (n.startsWith(q))
                return 0
            if (n.includes(q))
                return 1
            const rest = [e.genericName, e.comment].concat(e.keywords || []).join(" ").toLowerCase()
            return rest.includes(q) ? 2 : 9
        }
        return all.map(e => ({ e: e, s: score(e) }))
            .filter(x => x.s < 9)
            .sort((a, b) => a.s - b.s || a.e.name.localeCompare(b.e.name))
            .map(x => x.e)
            .slice(0, 40)
    }
    readonly property string expr: q.startsWith("=") ? q.slice(1).trim()
        : /^[0-9(.]/.test(q) && /[+\-*\/^%]| to /.test(q) ? q : ""
    property string asked: ""
    property string answer: ""
    onExprChanged: {
        answer = ""
        later.restart()
    }
    readonly property var rows: {
        const r = []
        if (expr && asked === expr && answer)
            r.push({ kind: "calc", text: answer })
        for (const e of apps)
            r.push({ kind: "app", e: e })
        if (q && !expr && apps.length === 0)
            r.push({ kind: "run", text: find.text.trim() })
        return r
    }

    Cmd {
        id: calc
        args: ["qalc", "-t", p.asked]
        onDone: out => p.answer = out.trim()
    }

    Timer {
        id: later
        interval: 150
        onTriggered: {
            if (calc.running) {
                restart()
            } else if (p.expr) {
                p.asked = p.expr
                calc.running = true
            }
        }
    }

    function go(row) {
        if (!row)
            return
        if (row.kind === "app")
            row.e.execute()
        else if (row.kind === "calc")
            Quickshell.execDetached(["sh", "-c", "printf '%s' \"$0\" | wl-copy", row.text])
        else
            Quickshell.execDetached(["sh", "-c", row.text])
        Sys.panel = ""
    }

    Rectangle {
        width: parent.width
        height: 30
        radius: 8
        color: Theme.card
        border.color: Theme.accent

        T {
            x: 9
            anchors.verticalCenter: parent.verticalCenter
            text: ""
            color: Theme.accent
        }

        TextInput {
            id: find
            x: 30
            width: parent.width - 40
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 12
            focus: true
            onTextChanged: view.currentIndex = 0
            onAccepted: p.go(p.rows[view.currentIndex])
            Keys.onDownPressed: view.incrementCurrentIndex()
            Keys.onUpPressed: view.decrementCurrentIndex()
        }
    }

    ListView {
        id: view
        width: parent.width
        height: Math.min(contentHeight, 380)
        clip: true
        model: p.rows
        currentIndex: 0
        highlightMoveDuration: 0

        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            width: ListView.view.width
            height: 34
            radius: 8
            color: ListView.isCurrentItem ? Theme.card : "transparent"

            Image {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                visible: row.modelData.kind === "app"
                source: row.modelData.kind === "app" ? Quickshell.iconPath(row.modelData.e.icon, true) : ""
                sourceSize.width: 22
                sourceSize.height: 22
                asynchronous: true
            }

            T {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                visible: row.modelData.kind !== "app"
                text: row.modelData.kind === "calc" ? "" : ""
                color: Theme.accent
                font.pixelSize: 16
            }

            Column {
                x: 40
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 50

                T {
                    width: parent.width
                    text: row.modelData.kind === "app" ? row.modelData.e.name : row.modelData.kind === "calc" ? "= " + row.modelData.text : "run: " + row.modelData.text
                }

                T {
                    width: parent.width
                    visible: row.modelData.kind === "app" && !!row.modelData.e.comment
                    text: row.modelData.kind === "app" ? row.modelData.e.comment : ""
                    color: Theme.muted
                    font.pixelSize: 11
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: p.go(row.modelData)
            }
        }
    }

    T {
        width: parent.width
        text: "Type to search   =5 km to mi   enter: open or copy"
        color: Theme.muted
        font.pixelSize: 11
    }
}
