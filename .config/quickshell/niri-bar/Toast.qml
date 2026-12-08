import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Item {
    id: toast
    required property var modelData
    readonly property var n: modelData
    readonly property bool critical: n.urgency === NotificationUrgency.Critical
    readonly property var def: n.actions.find(a => a.identifier === "default") || null
    readonly property var buttons: n.actions.filter(a => a.identifier !== "default")
    readonly property string pic: n.image || Notifs.icon(n)
    readonly property color tone: critical ? Theme.warn : Theme.accent
    property bool shown: false
    property bool leaving: false
    property bool byUser: false
    property real remain: 1

    function leave(user) {
        if (leaving)
            return
        byUser = user
        leaving = true
        gone.start()
    }

    height: leaving ? 0 : card.height
    opacity: shown && !leaving ? 1 : 0

    Behavior on height {
        enabled: toast.leaving
        NumberAnimation { duration: 240; easing.type: Easing.InOutCubic }
    }

    Behavior on opacity {
        NumberAnimation { duration: 220 }
    }

    Component.onCompleted: shown = true

    Timer {
        id: gone
        interval: 260
        onTriggered: toast.byUser ? toast.n.dismiss() : toast.n.expire()
    }

    NumberAnimation {
        target: toast
        property: "remain"
        from: 1
        to: 0
        duration: Cfg.toastSecs * 1000
        running: !toast.critical
        paused: running && (hov.hovered || reply.activeFocus)
        onFinished: toast.leave(false)
    }

    Rectangle {
        id: card
        width: parent.width
        height: body.implicitHeight + 26
        radius: 12
        color: "#f20d0b14"
        border.color: toast.critical ? Theme.warn : hov.hovered ? Theme.accent : Theme.line
        clip: true
        x: !toast.shown || toast.leaving ? 90 : 0

        Behavior on x {
            enabled: !swipe.active
            NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
        }

        Behavior on height {
            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
        }

        Behavior on border.color {
            ColorAnimation { duration: 140 }
        }

        HoverHandler {
            id: hov
        }

        DragHandler {
            id: swipe
            yAxis.enabled: false
            xAxis.minimum: 0
            onActiveChanged: {
                if (active)
                    return
                if (card.x > 100)
                    toast.leave(true)
                else
                    card.x = 0
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton) {
                    Notifs.open(toast.n.desktopEntry, toast.n.appName)
                    if (toast.def) {
                        toast.def.invoke()
                        return
                    }
                }
                toast.leave(true)
            }
        }

        Rectangle {
            width: 3
            height: parent.height - 24
            anchors.verticalCenter: parent.verticalCenter
            radius: 2
            color: toast.tone
        }

        Rectangle {
            id: frame
            x: 14
            y: 13
            width: 42
            height: 42
            radius: 9
            color: Theme.card
            clip: true

            Image {
                id: img
                anchors.fill: parent
                anchors.margins: toast.n.image ? 0 : 7
                source: toast.pic
                sourceSize.width: 84
                sourceSize.height: 84
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            T {
                anchors.centerIn: parent
                visible: img.status !== Image.Ready
                text: toast.critical ? "" : ""
                color: toast.tone
                font.pixelSize: 18
            }
        }

        Column {
            id: body
            x: 68
            y: 12
            width: parent.width - 82
            spacing: 4

            T {
                width: parent.width - 20
                text: (toast.n.appName || "system").toUpperCase()
                textFormat: Text.PlainText
                color: toast.tone
                font.pixelSize: 11
            }

            T {
                width: parent.width
                visible: text !== ""
                text: toast.n.summary
                textFormat: Text.PlainText
                font.pixelSize: 12
                font.bold: true
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }

            T {
                width: parent.width
                visible: text !== ""
                text: toast.n.body
                textFormat: Text.PlainText
                color: "#a29dbd"
                wrapMode: Text.Wrap
                maximumLineCount: hov.hovered ? 14 : 3
            }

            Rectangle {
                visible: toast.n.hints.value !== undefined
                width: parent.width
                height: 4
                radius: 2
                color: Theme.line

                Rectangle {
                    width: parent.width * Math.max(0, Math.min(100, toast.n.hints.value || 0)) / 100
                    height: parent.height
                    radius: 2
                    color: toast.tone
                }
            }

            Rectangle {
                visible: toast.n.hasInlineReply
                width: parent.width
                height: 26
                radius: 6
                color: Theme.card
                border.color: reply.activeFocus ? Theme.accent : Theme.line

                T {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    visible: reply.text === ""
                    text: toast.n.inlineReplyPlaceholder || "reply…"
                    color: Theme.muted
                }

                TextInput {
                    id: reply
                    anchors.fill: parent
                    anchors.margins: 6
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 11
                    clip: true
                    onAccepted: {
                        if (text)
                            toast.n.sendInlineReply(text)
                    }
                }
            }

            Flow {
                width: parent.width
                spacing: 6
                topPadding: 3

                Repeater {
                    model: toast.buttons

                    Btn {
                        required property var modelData
                        text: modelData.text
                        onClicked: modelData.invoke()
                    }
                }

                Btn {
                    visible: hov.hovered
                    icon: ""
                    text: "copy"
                    onClicked: Quickshell.execDetached(["sh", "-c", "printf '%s' \"$0\" | wl-copy", toast.n.body || toast.n.summary])
                }
            }
        }

        T {
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 10
            text: ""
            color: Theme.muted
            opacity: hov.hovered ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 120 }
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                onClicked: toast.leave(true)
            }
        }

        Rectangle {
            visible: !toast.critical
            x: 12
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 3
            width: (parent.width - 24) * toast.remain
            height: 2
            radius: 1
            color: toast.tone
            opacity: 0.7
        }
    }
}
