pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: s
    readonly property string dir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
    property string tab: "local"
    property string key: ""
    property string query: ""
    property string sorting: "toplist"
    property string categories: "010"
    property string purity: "100"
    readonly property ListModel results: ListModel {}
    property int page: 0
    property int lastPage: 1
    property string seed: ""
    property bool busy: false
    property string downloading: ""
    property string target: ""
    property string error: ""
    property int gen: 0

    function flip(bits, i) {
        const r = bits.split("")
        r[i] = r[i] === "1" ? "0" : "1"
        return r.includes("1") ? r.join("") : bits
    }

    function search() {
        gen++
        busy = false
        page = 0
        lastPage = 1
        seed = ""
        results.clear()
        more()
    }

    function more() {
        if (busy || page >= lastPage)
            return
        const n = gen
        busy = true
        error = ""
        const p = [
            "q=" + encodeURIComponent(query),
            "categories=" + categories,
            "purity=" + (key ? purity : purity.slice(0, 2) + "0"),
            "sorting=" + sorting,
            "atleast=1920x1080",
            "page=" + (page + 1)
        ]
        if (sorting === "toplist")
            p.push("topRange=1M")
        if (seed)
            p.push("seed=" + seed)
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || n !== s.gen)
                return
            s.busy = false
            if (x.status !== 200) {
                s.lastPage = s.page
                s.error = x.status === 401 ? "wrong api key" : x.status === 429 ? "too many requests, wait a minute" : "wallhaven is not reachable (" + x.status + ")"
                return
            }
            const r = JSON.parse(x.responseText)
            s.page = r.meta.current_page
            s.lastPage = r.meta.last_page
            s.seed = r.meta.seed || ""
            for (const w of r.data)
                s.results.append({ wid: w.id, path: w.path, thumb: w.thumbs.large, resolution: w.resolution, size: w.file_size })
        }
        x.open("GET", "https://wallhaven.cc/api/v1/search?" + p.join("&"))
        if (key)
            x.setRequestHeader("X-API-Key", key)
        x.send()
    }

    function apply(item) {
        if (dl.running || !/^[a-z0-9]+$/.test(item.wid) || !item.path.startsWith("https://w.wallhaven.cc/"))
            return
        target = dir + "/wallhaven-" + item.wid + (item.path.endsWith(".png") ? ".png" : ".jpg")
        downloading = item.wid
        error = ""
        dl.args = ["sh", "-c", "[ -s \"$1\" ] || { curl -fsSL --max-time 90 -o \"$1.part\" \"$0\" && mv \"$1.part\" \"$1\"; } && echo ok", item.path, target]
        dl.running = true
    }

    function saveKey(k) {
        key = k.trim()
        keyFile.setText(key)
    }

    Cmd {
        id: dl
        onDone: out => {
            if (out.trim() === "ok")
                Cfg.wallpaper = s.target
            else
                s.error = "download failed"
            s.downloading = ""
        }
    }

    FileView {
        id: keyFile
        path: Quickshell.env("HOME") + "/.local/state/niri-bar/wallhaven.key"
        blockLoading: true
        atomicWrites: false
        printErrors: false
    }

    Component.onCompleted: key = keyFile.text().trim()
}
