pragma Singleton
import QtQuick

QtObject {
    readonly property real s: Cfg.barScale
    readonly property int bar: Math.round(30 * s)
    readonly property int edge: bar + (Cfg.barFloat ? 8 : 0)
    readonly property color bg: "#0d0b14"
    readonly property color card: "#16131f"
    readonly property color line: "#2a2640"
    readonly property color fg: "#c8c3e0"
    readonly property color dim: "#6b6785"
    readonly property color muted: "#a19cc0"
    readonly property color accent: Cfg.accent
    readonly property color warn: "#e06c75"
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string ui: "Inter"
}
