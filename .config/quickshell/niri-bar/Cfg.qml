pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    property alias accent: a.accent
    property alias h24: a.h24
    property alias wallpaper: a.wallpaper
    property alias dnd: a.dnd
    property alias toastSecs: a.toastSecs
    property alias osd: a.osd
    property alias caffeine: a.caffeine
    property alias idleMin: a.idleMin
    property alias lockMin: a.lockMin
    property alias night: a.night
    property alias nightTemp: a.nightTemp
    property alias quickTiles: a.quickTiles
    property alias autoAccent: a.autoAccent
    property alias recAudio: a.recAudio
    property alias recMic: a.recMic
    property alias barL: a.barL
    property alias barC: a.barC
    property alias barR: a.barR
    property alias barButtons: a.barButtons
    property alias barBottom: a.barBottom
    property alias barFloat: a.barFloat
    property alias barScale: a.barScale
    property alias barGap: a.barGap
    property alias barOpacity: a.barOpacity

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/niri-bar/settings.json"
        blockLoading: true
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter()
        }

        adapter: JsonAdapter {
            id: a
            property string accent: "#8b7bd8"
            property bool h24: true
            property string wallpaper: Quickshell.env("HOME") + "/Pictures/Wallpapers/default.jpg"
            property bool dnd: false
            property int toastSecs: 6
            property bool osd: true
            property bool caffeine: false
            property int idleMin: 0
            property int lockMin: 10
            property bool night: false
            property int nightTemp: 4300
            property var quickTiles: ["wifi", "bt", "dnd", "night", "awake", "mic"]
            property bool autoAccent: true
            property bool recAudio: true
            property bool recMic: false
            property var barL: ["ws"]
            property var barC: []
            property var barR: ["rec", "media", "cpu", "ram", "disk", "sep", "vol", "mic", "bri", "sep", "net", "bt", "bat", "sep", "tray", "lang", "clip", "notif", "quick", "set", "sep", "clock"]
            property var barButtons: []
            property bool barBottom: false
            property bool barFloat: false
            property real barScale: 1.1
            property int barGap: 14
            property real barOpacity: 1
        }
    }
}
