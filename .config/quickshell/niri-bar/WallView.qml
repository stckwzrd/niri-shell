import QtQuick
import Qt.labs.folderlistmodel
import Quickshell

Item {
    id: v
    focus: true

    readonly property bool web: Walls.tab === "web"
    property bool keyRow: false

    function open(tab) {
        Walls.tab = tab
        if (tab === "web") {
            if (Walls.results.count === 0)
                Walls.search()
            find.forceActiveFocus()
        } else {
            localGrid.forceActiveFocus()
        }
    }

    Component.onCompleted: open(Walls.tab)

    Keys.onEscapePressed: Sys.picker = ""
    Keys.onTabPressed: open(web ? "local" : "web")

    Row {
        id: tabs
        spacing: 8

        Btn {
            icon: ""
            text: "local"
            on: !v.web
            onClicked: v.open("local")
        }

        Btn {
            icon: ""
            text: "wallhaven"
            on: v.web
            onClicked: v.open("web")
        }
    }

    T {
        anchors.right: parent.right
        anchors.verticalCenter: tabs.verticalCenter
        text: ""
        color: Theme.muted
        font.pixelSize: 18

        MouseArea {
            anchors.fill: parent
            anchors.margins: -8
            onClicked: Sys.picker = ""
        }
    }

    Column {
        id: tools
        anchors.top: tabs.bottom
        anchors.topMargin: 12
        width: parent.width
        spacing: 8

        Rectangle {
            visible: v.web
            width: parent.width
            height: 34
            radius: 6
            color: Theme.card
            border.color: find.activeFocus ? Theme.accent : Theme.line

            T {
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: Theme.accent
            }

            TextInput {
                id: find
                x: 34
                width: parent.width - 44
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: 13
                text: Walls.query
                onAccepted: {
                    Walls.query = text
                    Walls.search()
                }
                Keys.onDownPressed: webGrid.forceActiveFocus()
            }
        }

        Flow {
            visible: v.web
            width: parent.width
            spacing: 6

            Repeater {
                model: [["toplist", "top"], ["relevance", "relevant"], ["date_added", "latest"], ["favorites", "favorites"], ["random", "random"]]

                Btn {
                    required property var modelData
                    text: modelData[1]
                    on: Walls.sorting === modelData[0]
                    onClicked: {
                        Walls.sorting = modelData[0]
                        Walls.query = find.text
                        Walls.search()
                    }
                }
            }

            Item {
                width: 14
                height: 1
            }

            Repeater {
                model: ["general", "anime", "people"]

                Btn {
                    required property string modelData
                    required property int index
                    text: modelData
                    on: Walls.categories[index] === "1"
                    onClicked: {
                        Walls.categories = Walls.flip(Walls.categories, index)
                        Walls.search()
                    }
                }
            }

            Item {
                width: 14
                height: 1
            }

            Repeater {
                model: ["sfw", "sketchy", "nsfw"]

                Btn {
                    required property string modelData
                    required property int index
                    visible: index < 2 || Walls.key !== ""
                    text: modelData
                    on: Walls.purity[index] === "1"
                    onClicked: {
                        Walls.purity = Walls.flip(Walls.purity, index)
                        Walls.search()
                    }
                }
            }

            Item {
                width: 14
                height: 1
            }

            Btn {
                icon: ""
                text: Walls.key ? "api key set" : "add api key"
                on: v.keyRow
                onClicked: v.keyRow = !v.keyRow
            }
        }

        Row {
            visible: v.web && v.keyRow
            width: parent.width
            spacing: 6

            Rectangle {
                width: parent.width - save.width - forget.width - 12
                height: 28
                radius: 6
                color: Theme.card
                border.color: Theme.accent

                TextInput {
                    id: keyInput
                    anchors.fill: parent
                    anchors.margins: 7
                    echoMode: TextInput.Password
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 11
                    onAccepted: save.clicked()
                    onVisibleChanged: if (visible) forceActiveFocus()
                }
            }

            Btn {
                id: save
                text: "save"
                onClicked: {
                    if (!keyInput.text.trim())
                        return
                    Walls.saveKey(keyInput.text)
                    keyInput.text = ""
                    v.keyRow = false
                    Walls.search()
                }
            }

            Btn {
                id: forget
                text: "forget"
                confirm: true
                onClicked: {
                    Walls.saveKey("")
                    v.keyRow = false
                    Walls.search()
                }
            }
        }
    }

    GridView {
        id: localGrid
        visible: !v.web
        anchors.top: tools.bottom
        anchors.topMargin: 8
        anchors.bottom: foot.top
        anchors.bottomMargin: 8
        width: parent.width
        clip: true
        cellWidth: Math.floor(width / 4)
        cellHeight: Math.floor(cellWidth * 0.6)

        Keys.onReturnPressed: if (currentItem) Cfg.wallpaper = currentItem.filePath

        model: FolderListModel {
            folder: "file://" + Walls.dir
            nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
            showDirs: false
            sortField: FolderListModel.Time
        }

        delegate: Item {
            id: cell
            required property string filePath
            required property int index
            width: localGrid.cellWidth
            height: localGrid.cellHeight

            Rectangle {
                anchors.fill: parent
                anchors.margins: 6
                radius: 8
                color: Theme.card
                border.width: Cfg.wallpaper === cell.filePath || (cell.GridView.isCurrentItem && localGrid.activeFocus) ? 3 : 0
                border.color: Cfg.wallpaper === cell.filePath ? Theme.accent : Theme.fg
                scale: lh.hovered ? 1.04 : 1

                Behavior on scale {
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }

                HoverHandler {
                    id: lh
                }

                Image {
                    anchors.fill: parent
                    anchors.margins: 3
                    source: "file://" + cell.filePath
                    sourceSize.width: 320
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    clip: true
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        localGrid.currentIndex = cell.index
                        if (mouse.button === Qt.LeftButton)
                            Cfg.wallpaper = cell.filePath
                        else
                            trash.visible = !trash.visible
                    }
                }

                Btn {
                    id: trash
                    visible: false
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 8
                    icon: ""
                    text: Cfg.wallpaper === cell.filePath ? "in use" : "to trash"
                    onClicked: {
                        if (Cfg.wallpaper !== cell.filePath)
                            Quickshell.execDetached(["gio", "trash", cell.filePath])
                    }
                }
            }
        }
    }

    GridView {
        id: webGrid
        visible: v.web
        anchors.fill: localGrid
        clip: true
        cellWidth: Math.floor(width / 4)
        cellHeight: Math.floor(cellWidth * 0.6)
        model: Walls.results

        onAtYEndChanged: if (atYEnd && v.web && count > 0) Walls.more()
        Keys.onReturnPressed: if (currentItem) Walls.apply(Walls.results.get(currentIndex))
        Keys.onPressed: e => {
            if (e.text === "/") {
                find.forceActiveFocus()
                e.accepted = true
            }
        }

        delegate: Item {
            id: wcell
            required property int index
            required property string wid
            required property string thumb
            required property string resolution
            required property real size
            width: webGrid.cellWidth
            height: webGrid.cellHeight

            Rectangle {
                anchors.fill: parent
                anchors.margins: 6
                radius: 8
                color: Theme.card
                border.width: wcell.GridView.isCurrentItem && webGrid.activeFocus ? 3 : 0
                border.color: Theme.fg
                scale: wh.hovered ? 1.04 : 1

                Behavior on scale {
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }

                HoverHandler {
                    id: wh
                }

                Image {
                    anchors.fill: parent
                    anchors.margins: 3
                    source: wcell.thumb
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    clip: true
                    opacity: status === Image.Ready ? 1 : 0

                    Behavior on opacity {
                        NumberAnimation { duration: 250 }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.margins: 8
                    width: res.implicitWidth + 12
                    height: 18
                    radius: 8
                    color: "#cc000000"
                    opacity: wh.hovered ? 1 : 0

                    T {
                        id: res
                        anchors.centerIn: parent
                        text: wcell.resolution + "  " + (wcell.size / 1048576).toFixed(1) + " MB"
                        font.pixelSize: 10
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: "#bb000000"
                    visible: Walls.downloading === wcell.wid

                    T {
                        anchors.centerIn: parent
                        text: "  downloading…"
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        webGrid.currentIndex = wcell.index
                        Walls.apply(Walls.results.get(wcell.index))
                    }
                }
            }
        }
    }

    T {
        id: foot
        anchors.bottom: parent.bottom
        width: parent.width
        color: v.web && Walls.error ? Theme.warn : Theme.dim
        text: !v.web ? "click or enter: apply   right click: delete   tab: wallhaven   esc: close"
            : Walls.error ? Walls.error
            : Walls.busy ? "loading…"
            : Walls.results.count === 0 ? "nothing found"
            : "click or enter: download and apply   /: search   tab: local   esc: close   page " + Walls.page + "/" + Walls.lastPage
    }
}
