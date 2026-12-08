import QtQuick

DeskWidget {
    wid: "cal"
    width: 340
    height: Math.ceil((cal.implicitHeight + 24) / Wid.grid) * Wid.grid
    defX: parent.width - 392
    defY: 250

    CalPanel {
        id: cal
        x: 16
        y: 12
        width: 308
    }
}
