pragma Singleton
import Quickshell
import QtQuick

Singleton {
    id: s
    property int since: 0
    property int now: 0
    readonly property bool on: since > 0
    readonly property string time: {
        const t = Math.max(0, now - since)
        const p = n => (n < 10 ? "0" : "") + n
        return p(Math.floor(t / 60)) + ":" + p(t % 60)
    }

    function start(mode) {
        const audio = [Cfg.recAudio ? "default_output" : "", Cfg.recMic ? "default_input" : ""].filter(x => x).join("|")
        Sys.panel = ""
        Quickshell.execDetached([Quickshell.shellDir + "/helpers/record.sh", "start", mode, audio])
    }

    function stop() {
        Quickshell.execDetached([Quickshell.shellDir + "/helpers/record.sh", "stop"])
    }

    Cmd {
        id: status
        args: [Quickshell.shellDir + "/helpers/record.sh", "status"]
        onDone: out => s.since = parseInt(out) || 0
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            s.now = Math.floor(Date.now() / 1000)
            status.running = true
        }
    }
}
