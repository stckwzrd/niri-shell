import QtQuick

Text {
    color: Theme.fg
    font.family: /[-]/.test(text) ? Theme.font : Theme.ui
    font.pixelSize: 12
    font.features: ({ tnum: 1 })
    elide: Text.ElideRight
}
