import QtQuick

Rectangle {
    id: root
    width: 1536
    height: 864
    color: "#07060b"

    readonly property color fg: "#e8e4f8"
    readonly property color muted: "#a19cc0"
    readonly property color card: "#16131f"
    readonly property color line: "#2a2640"
    readonly property color accent: config.accent || "#8b7bd8"
    readonly property string icons: "JetBrainsMono Nerd Font"
    property int session: sessionModel.lastIndex
    property string error: ""
    property date now: new Date()

    function login() {
        error = ""
        sddm.login(user.text, password.text, session)
    }

    FontLoader {
        id: regular
        source: "fonts/Inter-Regular.ttf"
    }

    FontLoader {
        source: "fonts/Inter-Medium.ttf"
    }

    FontLoader {
        source: "fonts/Inter-Bold.ttf"
    }

    readonly property string ui: regular.status === FontLoader.Ready ? regular.name : "Inter"

    Connections {
        target: sddm

        function onLoginFailed() {
            root.error = "Wrong password"
            password.text = ""
            password.forceActiveFocus()
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Image {
        anchors.fill: parent
        source: config.background || ""
        sourceSize: Qt.size(root.width, root.height)
        fillMode: Image.PreserveAspectCrop
    }

    Item {
        width: 1536
        height: 864
        anchors.centerIn: parent
        scale: Math.min(root.width / width, root.height / height)

        Column {
            x: 160
            anchors.verticalCenter: parent.verticalCenter
            width: 320

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatTime(root.now, "HH")
                color: root.fg
                font.family: root.ui
                font.pixelSize: 220
                font.weight: Font.Bold
                height: 210
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatTime(root.now, "mm")
                color: root.accent
                font.family: root.ui
                font.pixelSize: 220
                font.weight: Font.Bold
                height: 250
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatDate(root.now, "dddd").toUpperCase()
                color: root.fg
                font.family: root.ui
                font.pixelSize: 22
                font.weight: Font.Bold
                font.letterSpacing: 10
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                topPadding: 8
                text: Qt.formatDate(root.now, "d MMMM yyyy")
                color: root.muted
                font.family: root.ui
                font.pixelSize: 17
            }
        }

        Rectangle {
            x: 1038
            anchors.verticalCenter: parent.verticalCenter
            width: 360
            height: form.implicitHeight + 64
            radius: 28
            color: "#d916131f"
            border.color: "#24c8c3e0"

            Column {
                id: form
                anchors.centerIn: parent
                width: 290
                spacing: 14

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 112
                    height: 112
                    radius: 56
                    color: "#0d0b14"
                    border.width: 3
                    border.color: root.accent

                    Text {
                        anchors.centerIn: parent
                        text: ""
                        color: root.accent
                        font.family: root.icons
                        font.pixelSize: 56
                    }
                }

                TextInput {
                    id: user
                    width: parent.width
                    horizontalAlignment: TextInput.AlignHCenter
                    text: userModel.lastUser
                    color: root.fg
                    font.family: root.ui
                    font.pixelSize: 24
                    font.weight: Font.Bold
                    selectByMouse: true
                    selectionColor: root.accent
                    KeyNavigation.tab: password
                    onAccepted: password.forceActiveFocus()

                    Text {
                        anchors.centerIn: parent
                        visible: user.text === "" && !user.activeFocus
                        text: "User name"
                        color: root.muted
                        font.family: root.ui
                        font.pixelSize: 18
                    }
                }

                Repeater {
                    model: userModel

                    Item {
                        visible: false
                        Component.onCompleted: {
                            if (index === 0 && user.text === "")
                                user.text = model.name
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 52
                    radius: 26
                    color: "#07060b"
                    border.width: 2
                    border.color: root.error ? "#e06c75" : password.activeFocus ? root.accent : root.line

                    TextInput {
                        id: password
                        anchors.fill: parent
                        anchors.leftMargin: 22
                        anchors.rightMargin: 22
                        verticalAlignment: TextInput.AlignVCenter
                        horizontalAlignment: TextInput.AlignHCenter
                        echoMode: TextInput.Password
                        clip: true
                        color: root.fg
                        font.pixelSize: 18
                        KeyNavigation.tab: user
                        onTextEdited: root.error = ""
                        onAccepted: root.login()
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: password.text === ""
                        text: root.error || "Password"
                        color: root.error ? "#e06c75" : root.muted
                        font.family: root.ui
                        font.pixelSize: 15
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: keyboard.capsLock ? "Caps Lock is on" : keyboard.layouts.length ? "  " + keyboard.layouts[keyboard.currentLayout].longName : ""
                    color: keyboard.capsLock ? "#e5c07b" : root.muted
                    font.pixelSize: 13

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        onClicked: keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
                    }
                }

                Flow {
                    width: parent.width
                    spacing: 6
                    topPadding: 6

                    Repeater {
                        model: sessionModel

                        Rectangle {
                            width: name.implicitWidth + 22
                            height: 30
                            radius: 8
                            color: root.session === index ? root.accent : root.line

                            Text {
                                id: name
                                anchors.centerIn: parent
                                text: model.name
                                color: root.session === index ? "#0d0b14" : root.fg
                                font.family: root.ui
                                font.pixelSize: 13
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    root.session = index
                                    password.forceActiveFocus()
                                }
                            }
                        }
                    }
                }
            }
        }

        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 32
            spacing: 10

            Repeater {
                model: [["", "Sleep"], ["", "Restart"], ["", "Shut down"]]

                Rectangle {
                    width: label.implicitWidth + 28
                    height: 36
                    radius: 10
                    color: hover.containsMouse ? root.line : root.card

                    Text {
                        id: label
                        anchors.centerIn: parent
                        text: modelData[0] + "  " + modelData[1]
                        color: root.fg
                        font.family: root.icons
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: index === 0 ? sddm.suspend() : index === 1 ? sddm.reboot() : sddm.powerOff()
                    }
                }
            }
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}
