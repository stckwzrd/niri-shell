import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Column {
    id: p
    width: parent.width
    spacing: 10

    readonly property var all: Pipewire.nodes.values
    readonly property var sinks: all.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property var sources: all.filter(n => !n.isSink && !n.isStream && n.audio)
    readonly property var apps: all.filter(n => n.isStream && n.audio && (n.properties["media.class"] || "") === "Stream/Output/Audio")

    PwObjectTracker {
        objects: p.all
    }

    T {
        text: "Output"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    AudioRow {
        width: parent.width
        node: Pipewire.defaultAudioSink
    }

    Repeater {
        model: p.sinks.filter(n => n !== Pipewire.defaultAudioSink)

        T {
            required property var modelData
            width: p.width
            font.family: Theme.ui
            text: "  " + (modelData.description || modelData.name)
            color: Theme.muted

            MouseArea {
                anchors.fill: parent
                onClicked: Pipewire.preferredDefaultAudioSink = parent.modelData
            }
        }
    }

    T {
        text: "Input"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    AudioRow {
        width: parent.width
        icon: ""
        node: Pipewire.defaultAudioSource
    }

    Repeater {
        model: p.sources.filter(n => n !== Pipewire.defaultAudioSource)

        T {
            required property var modelData
            width: p.width
            font.family: Theme.ui
            text: "  " + (modelData.description || modelData.name)
            color: Theme.muted

            MouseArea {
                anchors.fill: parent
                onClicked: Pipewire.preferredDefaultAudioSource = parent.modelData
            }
        }
    }

    T {
        visible: p.apps.length > 0
        text: "Apps"
        color: Theme.muted
        font.weight: Font.DemiBold
    }

    Repeater {
        model: p.apps

        AudioRow {
            required property var modelData
            width: p.width
            node: modelData
            icon: ""
        }
    }

    Row {
        spacing: 6

        Btn {
            text: "mixer"
            icon: ""
            onClicked: Quickshell.execDetached(["pavucontrol-qt"])
        }
    }
}
