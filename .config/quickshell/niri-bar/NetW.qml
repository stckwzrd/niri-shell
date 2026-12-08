import QtQuick

DeskWidget {
    id: w
    wid: "net"
    width: 340
    height: 140
    defX: 60
    defY: 510

    function fmt(b) {
        return b < 1024 ? Math.round(b) + " B/s" : b < 1048576 ? (b / 1024).toFixed(0) + " KB/s" : (b / 1048576).toFixed(1) + " MB/s"
    }

    readonly property real peak: Math.max(1024, ...Sys.rxHist, ...Sys.txHist)

    Spark {
        x: 20
        y: 50
        width: parent.width - 40
        height: 60
        values: Sys.rxHist
        maxv: w.peak
    }

    Spark {
        x: 20
        y: 50
        width: parent.width - 40
        height: 60
        values: Sys.txHist
        maxv: w.peak
        color: Theme.muted
    }

    T {
        x: 20
        y: 14
        text: Sys.netName
        color: Theme.muted
        font.pixelSize: 11
    }

    T {
        x: 20
        y: 28
        text: "  " + w.fmt(Sys.rx)
        color: Theme.accent
    }

    T {
        anchors.right: parent.right
        anchors.rightMargin: 20
        y: 28
        text: "  " + w.fmt(Sys.tx)
    }
}
