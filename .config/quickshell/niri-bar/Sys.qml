pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: s

    property var workspaces: []
    property var layouts: []
    property int layoutIdx: 0
    property int cpu: 0
    property int ram: 0
    property int disk: 0
    property int bri: 100
    property int cap: 100
    property int chg: 0
    property int temp: 0
    property int freq: 0
    property real rx: 0
    property real tx: 0
    property var cpuHist: []
    property var rxHist: []
    property var txHist: []
    property string focusedOutput: ""
    property string panel: ""
    property string panelOut: ""
    property real panelX: -1
    property string picker: ""
    property string editor: ""
    property string sheet: ""
    property string back: ""
    property var tipItem: null
    property real tipX: 0
    property string tipOut: ""
    property string netType: "-"
    property string netName: "off"

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property int vol: sink && sink.audio ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool volMuted: sink && sink.audio ? sink.audio.muted : false
    readonly property int mic: source && source.audio ? Math.round(source.audio.volume * 100) : 0
    readonly property bool micMuted: source && source.audio ? source.audio.muted : false

    function toggle(name, out, x) {
        if (panel === name && panelOut === out) {
            panel = ""
        } else {
            back = ""
            panelX = x === undefined ? -1 : x
            panelOut = out
            panel = name
        }
    }

    function toggleBt(ad) {
        if (ad.enabled)
            ad.enabled = false
        else
            Quickshell.execDetached(["sh", "-c", "rfkill unblock bluetooth && sleep 1 && bluetoothctl power on"])
    }

    function drill(name) {
        back = panel
        panel = name
    }

    function goBack() {
        const name = back
        back = ""
        panel = name
    }

    onPanelChanged: {
        if (!panel)
            back = ""
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource].filter(n => n)
    }

    Process {
        running: true
        command: ["niri", "msg", "--json", "event-stream"]
        stdout: SplitParser {
            onRead: line => {
                const ev = JSON.parse(line)
                if (ev.WorkspacesChanged) {
                    s.workspaces = ev.WorkspacesChanged.workspaces
                    const f = s.workspaces.find(w => w.is_focused)
                    if (f)
                        s.focusedOutput = f.output
                } else if (ev.WorkspaceActivated) {
                    const id = ev.WorkspaceActivated.id
                    const ws = s.workspaces.find(w => w.id === id)
                    if (ws && ev.WorkspaceActivated.focused)
                        s.focusedOutput = ws.output
                    if (ws)
                        s.workspaces = s.workspaces.map(w => w.output === ws.output ? Object.assign({}, w, { is_active: w.id === id }) : w)
                } else if (ev.KeyboardLayoutsChanged) {
                    s.layouts = ev.KeyboardLayoutsChanged.keyboard_layouts.names
                    s.layoutIdx = ev.KeyboardLayoutsChanged.keyboard_layouts.current_idx
                } else if (ev.KeyboardLayoutSwitched) {
                    s.layoutIdx = ev.KeyboardLayoutSwitched.idx
                }
            }
        }
    }

    Process {
        running: true
        command: ["sh", Quickshell.shellDir + "/stats.sh"]
        stdout: SplitParser {
            onRead: line => {
                const p = line.split(" ")
                s.cpu = +p[0]
                s.ram = +p[1]
                s.disk = +p[2]
                s.bri = +p[3]
                s.cap = +p[4]
                s.chg = +p[5]
                s.temp = +p[6]
                s.freq = +p[7]
                s.rx = +p[8]
                s.tx = +p[9]
                s.cpuHist = s.cpuHist.concat(s.cpu).slice(-40)
                s.rxHist = s.rxHist.concat(s.rx).slice(-40)
                s.txHist = s.txHist.concat(s.tx).slice(-40)
                s.netType = p[10]
                s.netName = p.slice(11).join(" ")
            }
        }
    }
}
