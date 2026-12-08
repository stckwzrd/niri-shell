pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: s
    property var history: []
    property int unread: 0
    readonly property var toasts: server.trackedNotifications

    function lookup(id, app) {
        return DesktopEntries.heuristicLookup(id || app)
            || DesktopEntries.heuristicLookup(app.replace(/ /g, ""))
            || DesktopEntries.applications.values.find(e => e.name === app)
            || null
    }

    function open(id, app) {
        const entry = lookup(id, app)
        if (!entry)
            return false
        windows.entry = entry
        windows.running = true
        return true
    }

    function icon(n) {
        const entry = lookup(n.desktopEntry, n.appName)
        const name = n.appIcon || (entry ? entry.icon : "")
        if (name.startsWith("/"))
            return "file://" + name
        if (name.startsWith("file://"))
            return name
        return name ? Quickshell.iconPath(name, true) : ""
    }

    function save() {
        file.setText(JSON.stringify(history))
    }

    function remove(i) {
        history = history.filter((_, j) => j !== i)
        save()
    }

    function clear() {
        history = []
        unread = 0
        save()
    }

    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        inlineReplySupported: true
        onNotification: n => {
            s.history = [{ app: n.appName, entry: n.desktopEntry, icon: s.icon(n), critical: n.urgency === NotificationUrgency.Critical, summary: n.summary, body: n.body, time: Date.now() }].concat(s.history).slice(0, 100)
            s.unread++
            s.save()
            if (!Cfg.dnd || n.urgency === NotificationUrgency.Critical)
                n.tracked = true
        }
    }

    Cmd {
        id: windows
        property var entry
        args: ["niri", "msg", "--json", "windows"]
        onDone: out => {
            const win = JSON.parse(out).find(w => w.app_id && s.lookup("", w.app_id)?.id === entry.id)
            if (win)
                Quickshell.execDetached(["niri", "msg", "action", "focus-window", "--id", String(win.id)])
            else
                entry.execute()
        }
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/state/niri-bar/history.json"
        blockLoading: true
        printErrors: false
    }

    Component.onCompleted: {
        try {
            history = JSON.parse(file.text())
        } catch (e) {
            history = []
        }
    }
}
