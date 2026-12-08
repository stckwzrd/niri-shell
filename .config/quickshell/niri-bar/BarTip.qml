import Quickshell
import QtQuick

Item {
    id: tip
    property string text
    anchors.fill: parent

    HoverHandler {
        id: hov
        onHoveredChanged: {
            if (hovered) {
                wait.restart()
                return
            }
            wait.stop()
            if (Sys.tipItem === tip)
                Sys.tipItem = null
        }
    }

    Timer {
        id: wait
        interval: 400
        onTriggered: {
            Sys.tipX = tip.mapToItem(null, tip.width / 2, 0).x
            Sys.tipOut = tip.QsWindow.window.screen.name
            Sys.tipItem = tip
        }
    }

    Component.onDestruction: {
        if (Sys.tipItem === tip)
            Sys.tipItem = null
    }
}
