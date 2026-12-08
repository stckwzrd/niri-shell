import QtQuick

DeskWidget {
    wid: "sys"
    width: 340
    height: 260
    defX: 60
    defY: 240

    Column {
        x: 20
        y: 16
        width: parent.width - 40
        spacing: 8

        Meter {
            width: parent.width
            label: "Processor"
            value: Sys.cpu
            text: Sys.cpu + "%   " + Sys.temp + "°C   " + (Sys.freq / 1000).toFixed(1) + " GHz"
        }

        Meter {
            width: parent.width
            label: "Memory"
            value: Sys.ram
            text: Sys.ram + "%"
        }

        Meter {
            width: parent.width
            label: "Disk"
            value: Sys.disk
            text: Sys.disk + "%"
        }

        Meter {
            width: parent.width
            label: "Battery"
            value: Sys.cap
            color: Sys.cap <= 15 && !Sys.chg ? Theme.warn : Theme.accent
            text: Sys.cap + "%" + (Sys.chg ? "  charging" : "")
        }

        Spark {
            width: parent.width
            height: 56
            values: Sys.cpuHist
        }
    }
}
