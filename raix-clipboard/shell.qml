import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    property bool opened: false
    property string search: ""

    readonly property color bg: "#F0181C27"
    readonly property color surface: "#252B39"
    readonly property color hover: "#343E50"
    readonly property color borderColor: "#414A5D"
    readonly property color foreground: "#E8ECF4"
    readonly property color muted: "#929DB1"
    readonly property color accent: "#A5B8E8"
    readonly property color danger: "#EF8792"

    ListModel {
        id: history
    }

    function refresh() {
        history.clear()
        loader.running = true
    }

    function toggle() {
        opened = !opened

        if (opened) {
            search = ""
            searchBox.text = ""
            refresh()
            searchBox.forceActiveFocus()
        }
    }

    function action(type, entry) {
        Quickshell.execDetached([
            "bash",
            Quickshell.shellDir + "/clipboard.sh",
            type,
            entry || ""
        ])
    }

    IpcHandler {
        target: "clipboard"

        function toggle(): void {
            root.toggle()
        }
    }

    Process {
        id: loader

        command: ["cliphist", "list"]

        stdout: SplitParser {
            onRead: line => {
                let tab = line.indexOf("\t")

                if (tab < 0)
                    return

                let preview = line.substring(tab + 1)

                history.append({
                    entry: line,
                    content: preview
                })
            }
        }
    }

    PanelWindow {
        id: popup

        visible: root.opened

        implicitWidth: 460
        implicitHeight: 540

        color: "transparent"
        focusable: true

        WlrLayershell.namespace: "raix-clipboard"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Rectangle {
            anchors.fill: parent

            radius: 24
            color: root.bg

            border.width: 1
            border.color: root.borderColor

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 14

                // Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 44

                        radius: 13
                        color: "#303B53"

                        Text {
                            anchors.centerIn: parent

                            text: "󰅇"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 23
                            color: root.accent
                        }
                    }

                    ColumnLayout {
                        spacing: 2

                        Text {
                            text: "Clipboard"
                            font.family: "Inter"
                            font.pixelSize: 21
                            font.bold: true
                            color: root.foreground
                        }

                        Text {
                            text: "Recent copied items"
                            font.family: "Inter"
                            font.pixelSize: 12
                            color: root.muted
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.preferredWidth: 34
                        Layout.preferredHeight: 34

                        radius: 10

                        color: closeMouse.containsMouse
                            ? root.hover : root.surface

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

                // Search
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46

                    radius: 13
                    color: root.surface
                    border.color: searchBox.activeFocus
                        ? root.accent : root.borderColor

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 12
                        spacing: 10

                        Text {
                            text: "󰍉"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 19
                            color: root.muted
                        }

                        TextField {
                            id: searchBox

                            Layout.fillWidth: true
                            background: null

                            placeholderText: "Search clipboard..."
                            placeholderTextColor: root.muted

                            color: root.foreground
                            font.family: "Inter"
                            font.pixelSize: 14

                            onTextChanged: {
                                root.search = text
                            }

                            Keys.onEscapePressed: {
                                root.opened = false
                            }

                            Keys.onDownPressed: {
                                list.forceActiveFocus()
                                list.currentIndex = 0
                            }
                        }
                    }
                }

                // History label
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "HISTORY"
                        font.family: "Inter"
                        font.pixelSize: 11
                        font.bold: true
                        font.letterSpacing: 1.5
                        color: root.muted
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: history.count + " items"
                        font.family: "Inter"
                        font.pixelSize: 12
                        color: root.muted
                    }
                }

                // Clipboard list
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

                        width: list.width

                        property bool matches:
                            root.search.length === 0 ||
                            content.toLowerCase().includes(
                                root.search.toLowerCase()
                            )

                        height: matches ? 76 : 0
                        visible: matches

                        Rectangle {
                            anchors.fill: parent

                            radius: 14

                            color: mouse.containsMouse
                                ? root.hover : root.surface

                            border.color: mouse.containsMouse
                                ? root.accent : root.borderColor

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 12

                                Rectangle {
                                    Layout.preferredWidth: 36
                                    Layout.preferredHeight: 36

                                    radius: 10
                                    color: "#35415A"

                                    Text {
                                        anchors.centerIn: parent

                                        text: "󰈙"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 18
                                        color: root.accent
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3

                                    Text {
                                        Layout.fillWidth: true

                                        text: item.content
                                        color: root.foreground

                                        font.family: "Inter"
                                        font.pixelSize: 14

                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                        wrapMode: Text.Wrap
                                    }

                                    Text {
                                        text: "Clipboard item"
                                        color: root.muted
                                        font.family: "Inter"
                                        font.pixelSize: 11
                                    }
                                }

                                Rectangle {
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28

                                    radius: 8
                                    color: deleteMouse.containsMouse
                                        ? "#51333D" : "transparent"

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

                                        onClicked: {
                                            root.action("delete", item.entry)
                                            refreshTimer.restart()
                                        }
                                    }
                                }
                            }

                            MouseArea {
                                id: mouse

                                anchors.fill: parent
                                anchors.rightMargin: 45

                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    root.action("copy", item.entry)
                                    root.opened = false
                                }
                            }
                        }
                    }
                }

                // Footer
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: root.borderColor
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "Raix Clipboard"
                        font.family: "Inter"
                        font.pixelSize: 12
                        color: root.muted
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.preferredWidth: 90
                        Layout.preferredHeight: 32

                        radius: 9
                        color: clearMouse.containsMouse
                            ? "#51333D" : root.surface

                        Text {
                            anchors.centerIn: parent

                            text: "Clear all"
                            color: root.danger
                            font.family: "Inter"
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: clearMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                root.action("clear", "")
                                refreshTimer.restart()
                            }
                        }
                    }
                }
            }
        }

        Shortcut {
            sequence: "Escape"
            onActivated: root.opened = false
        }
    }

    Timer {
        id: refreshTimer

        interval: 400
        onTriggered: root.refresh()
    }
}