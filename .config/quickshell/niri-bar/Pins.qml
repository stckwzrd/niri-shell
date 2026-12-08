pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: s
    property var items: []

    function save() {
        file.setText(JSON.stringify(items))
    }

    function add(text) {
        if (!text.trim() || items.includes(text))
            return
        items = [text].concat(items).slice(0, 50)
        save()
    }

    function remove(i) {
        items = items.filter((_, j) => j !== i)
        save()
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/state/niri-bar/pins.json"
        blockLoading: true
        printErrors: false
    }

    Component.onCompleted: {
        try {
            items = JSON.parse(file.text())
        } catch (e) {
            items = []
        }
    }
}
