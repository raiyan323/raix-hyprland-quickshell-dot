import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    // ===== CONFIG =====
    property bool opened: false
    property string search: ""
    property string configPath: Quickshell.env("HOME") + "/.config/quickshell/raix-settings/clipboard.json"

    property var defaults: ({
        background: "#F0181C27", surface: "#252B39", hover: "#343E50",
        borderColor: "#414A5D", foreground: "#E8ECF4", muted: "#929DB1",
        accent: "#A5B8E8", danger: "#EF8792",
        opacity: 0.94, width: 460, height: 540, radius: 24, borderWidth: 1,
        buttonRadius: 13, itemRadius: 14,
        fontFamily: "Inter", fontSize: 14, titleSize: 21, iconSize: 22,
        autoClose: true, autoFocus: true, refreshAfterAction: true
    })

    property var config: Object.assign({}, defaults)
    property bool configReady: false

    readonly property color bg: Qt.rgba(
        Qt.color(config.background).r,
        Qt.color(config.background).g,
        Qt.color(config.background).b,
        Number(config.opacity))

    readonly property color surface: config.surface
    readonly property color hover: config.hover
    readonly property color borderColor: config.borderColor
    readonly property color foreground: config.foreground
    readonly property color muted: config.muted
    readonly property color accent: config.accent
    readonly property color danger: config.danger

    function loadConfig() {
        try {
            const raw = configFile.text()
            const parsed = raw.trim().length > 0 ? JSON.parse(raw) : {}
            config = Object.assign({}, defaults, parsed)
        } catch (error) {
            console.warn("Clipboard config error:", error)
            config = Object.assign({}, defaults)
        }
        configReady = true
    }

    FileView {
        id: configFile
        path: root.configPath
        watchChanges: true
        onLoaded: root.loadConfig()
        onFileChanged: reload()
        onLoadFailed: error => {
            console.warn("Clipboard config load failed:", error)
            if (!root.configReady) {
                root.config = Object.assign({}, root.defaults)
                root.configReady = true
            }
        }
    }

    // ===== HISTORY AND ACTIONS =====
    ListModel { id: history }

    function refresh() {
        history.clear()
        loader.running = true
    }

    function toggle() {
        opened = !opened
        if (opened) {
            configFile.reload()
            search = ""
            searchBox.text = ""
            refresh()
            if (config.autoFocus)
                Qt.callLater(() => searchBox.forceActiveFocus())
        }
    }

    function action(type, entry) {
        Quickshell.execDetached(["bash", Quickshell.shellDir + "/clipboard.sh", type, entry || ""])
        if (config.refreshAfterAction)
            refreshTimer.restart()
    }

    function copyEntry(entry) {
        action("copy", entry)
        if (config.autoClose)
            opened = false
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void { root.toggle() }
    }

    Process {
        id: loader
        command: ["cliphist", "list"]
        stdout: SplitParser {
            onRead: line => {
                const tab = line.indexOf("\t")
                if (tab < 0)
                    return
                history.append({ entry: line, content: line.substring(tab + 1) })
            }
        }
    }

    Timer {
        id: refreshTimer
        interval: 400
        onTriggered: root.refresh()
    }

    // ===== POPUP =====
    PanelWindow {
        id: popup
        visible: root.opened
        implicitWidth: Number(root.config.width)
        implicitHeight: Number(root.config.height)
        color: "transparent"
        focusable: true

        WlrLayershell.namespace: "raix-clipboard"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Shortcut {
            sequence: "Escape"
            onActivated: root.opened = false
        }

        Rectangle {
            anchors.fill: parent
            radius: Number(root.config.radius)
            color: root.bg
            border.width: Number(root.config.borderWidth)
            border.color: root.borderColor

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 14

                // HEADER
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 44
                        radius: Number(root.config.buttonRadius)
                        color: root.surface
                        Text {
                            anchors.centerIn: parent
                            text: "󰅇"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: Number(root.config.iconSize) + 1
                            color: root.accent
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Text {
                            text: "Clipboard"
                            font.family: root.config.fontFamily
                            font.pixelSize: Number(root.config.titleSize)
                            font.bold: true
                            color: root.foreground
                        }
                        Text {
                            text: "Recent copied items"
                            font.family: root.config.fontFamily
                            font.pixelSize: Number(root.config.fontSize) - 2
                            color: root.muted
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        Layout.preferredWidth: 34
                        Layout.preferredHeight: 34
                        radius: Number(root.config.buttonRadius)
                        color: closeMouse.containsMouse ? root.hover : root.surface
                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            font.pixelSize: 23
                            color: root.foreground
                        }
                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.opened = false
                        }
                    }
                }

                // SEARCH
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    radius: Number(root.config.buttonRadius)
                    color: root.surface
                    border.width: 1
                    border.color: searchBox.activeFocus ? root.accent : root.borderColor

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 12
                        spacing: 10

                        Text {
                            text: "󰍉"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: Number(root.config.iconSize) - 3
                            color: root.muted
                        }

                        TextField {
                            id: searchBox
                            Layout.fillWidth: true
                            background: null
                            placeholderText: "Search clipboard..."
                            placeholderTextColor: root.muted
                            color: root.foreground
                            font.family: root.config.fontFamily
                            font.pixelSize: Number(root.config.fontSize)
                            onTextChanged: root.search = text
                            Keys.onEscapePressed: root.opened = false
                            Keys.onDownPressed: {
                                list.forceActiveFocus()
                                list.currentIndex = 0
                            }
                        }
                    }
                }

                // HISTORY LABEL
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "HISTORY"
                        font.family: root.config.fontFamily
                        font.pixelSize: 11
                        font.bold: true
                        font.letterSpacing: 1.5
                        color: root.muted
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: history.count + " items"
                        font.family: root.config.fontFamily
                        font.pixelSize: Number(root.config.fontSize) - 2
                        color: root.muted
                    }
                }

                // LIST
                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    model: history
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Item {
                        id: item
                        required property string entry
                        required property string content
                        required property int index

                        property bool matches: root.search.length === 0 ||
                            content.toLowerCase().includes(root.search.toLowerCase())

                        width: list.width
                        height: matches ? Math.max(76, Number(root.config.fontSize) * 3 + 36) : 0
                        visible: matches

                        Rectangle {
                            anchors.fill: parent
                            radius: Number(root.config.itemRadius)
                            color: mouse.containsMouse ? root.hover : root.surface
                            border.width: 1
                            border.color: mouse.containsMouse ? root.accent : root.borderColor

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 12

                                Rectangle {
                                    Layout.preferredWidth: 36
                                    Layout.preferredHeight: 36
                                    radius: 10
                                    color: root.hover
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰈙"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: Number(root.config.iconSize) - 4
                                        color: root.accent
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text {
                                        Layout.fillWidth: true
                                        text: item.content
                                        textFormat: Text.PlainText
                                        color: root.foreground
                                        font.family: root.config.fontFamily
                                        font.pixelSize: Number(root.config.fontSize)
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                        wrapMode: Text.Wrap
                                    }
                                    Text {
                                        text: "Clipboard item"
                                        color: root.muted
                                        font.family: root.config.fontFamily
                                        font.pixelSize: 11
                                    }
                                }

                                Rectangle {
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28
                                    radius: 8
                                    color: deleteMouse.containsMouse ? "#51333D" : "transparent"
                                    Text {
                                        anchors.centerIn: parent
                                        text: "×"
                                        font.pixelSize: 19
                                        color: root.muted
                                    }
                                    MouseArea {
                                        id: deleteMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.action("delete", item.entry)
                                    }
                                }
                            }

                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                anchors.rightMargin: 45
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.copyEntry(item.entry)
                            }
                        }
                    }
                }

                // FOOTER
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: root.borderColor
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Raix Clipboard"
                        font.family: root.config.fontFamily
                        font.pixelSize: Number(root.config.fontSize) - 2
                        color: root.muted
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        Layout.preferredWidth: 90
                        Layout.preferredHeight: 32
                        radius: Number(root.config.buttonRadius)
                        color: clearMouse.containsMouse ? "#51333D" : root.surface
                        Text {
                            anchors.centerIn: parent
                            text: "Clear all"
                            color: root.danger
                            font.family: root.config.fontFamily
                            font.pixelSize: Number(root.config.fontSize) - 2
                        }
                        MouseArea {
                            id: clearMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.action("clear", "")
                        }
                    }
                }
            }
        }
    }
}