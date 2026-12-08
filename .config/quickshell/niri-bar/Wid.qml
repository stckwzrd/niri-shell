pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: s
    property var cfg: ({})
    property bool edit: false
    property var extra: []
    readonly property int grid: 20

    function snap(v) {
        return Math.round(v / grid) * grid
    }

    function get(id, key, def) {
        const c = cfg[id]
        return c && c[key] !== undefined ? c[key] : def
    }

    function set(id, patch) {
        const n = Object.assign({}, cfg)
        n[id] = Object.assign({}, n[id], patch)
        cfg = n
        file.setText(JSON.stringify(cfg))
    }

    function reset() {
        cfg = {}
        file.setText("{}")
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/state/niri-bar/widgets.json"
        blockLoading: true
        printErrors: false
    }

    Component.onCompleted: {
        try {
            cfg = JSON.parse(file.text())
        } catch (e) {
            cfg = {}
        }
    }
}
