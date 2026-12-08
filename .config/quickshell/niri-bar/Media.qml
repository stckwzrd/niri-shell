pragma Singleton
import Quickshell
import Quickshell.Services.Mpris
import QtQuick

Singleton {
    readonly property var list: Mpris.players.values
    readonly property var player: list.find(p => p.isPlaying) || list[0] || null
    readonly property bool has: player !== null
    readonly property bool playing: player ? player.isPlaying : false
    readonly property string title: player ? player.trackTitle : ""
    readonly property string artist: player ? player.trackArtist : ""
    readonly property string art: player ? player.trackArtUrl : ""

    function toggle() {
        if (player && player.canTogglePlaying)
            player.togglePlaying()
    }

    function next() {
        if (player && player.canGoNext)
            player.next()
    }

    function prev() {
        if (player && player.canGoPrevious)
            player.previous()
    }

    Timer {
        interval: 1000
        running: Media.playing
        repeat: true
        onTriggered: Media.player.positionChanged()
    }
}
