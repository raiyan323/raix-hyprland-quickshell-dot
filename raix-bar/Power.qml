import QtQuick
import Quickshell
import Quickshell.Wayland

Item {
    id: root

    width: 24
    height: 28

    property bool opened: false
    property string pendingAction: ""

    readonly property string iconFont: "JetBrainsMono Nerd Font"

    readonly property color background: "#f21a1d28"
    readonly property color surface: "#292e3d"
    readonly property color hoverColor: "#394156"
    readonly property color borderColor: "#41485b"
    readonly property color foreground: "#f1f2f8"
    readonly property color muted: "#a6aec2"
    readonly property color accent: "#a9b8db"
    readonly property color danger: "#ed8796"

    function executeAction(action) {
        opened = false
        pendingAction = ""

        switch (action) {
        case "Lock":
            Quickshell.execDetached(["hyprlock"])
            break

        case "Logout":
            Quickshell.execDetached([
                "hyprctl", "dispatch", "exit"
            ])
            break

        case "Restart":
            Quickshell.execDetached([
                "systemctl", "reboot"
            ])
            break

        case "Shutdown":
            Quickshell.execDetached([
                "systemctl", "poweroff"
            ])
            break
        }
    }

    function actionIcon(action) {
        switch (action) {
        case "Lock": return "󰌾"
        case "Logout": return "󰍃"
        case "Restart": return "󰜉"
        case "Shutdown": return "󰐥"
        default: return "󰋗"
        }
    }

    // ================= BAR BUTTON =================

    Rectangle {
        anchors.fill: parent
        radius: 14

        color: powerMouse.containsMouse || root.opened
            ? "#40FFFFFF"
            : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 180
            }
        }

        Text {
            anchors.centerIn: parent

            text: "󰐥"
            color: root.opened
                ? root.accent
                : "#ffffff"

            font.family: root.iconFont
            font.pixelSize: 20
        }

        MouseArea {
            id: powerMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: {
                root.pendingAction = ""
                root.opened = !root.opened
            }
        }
    }

    // ================= POWER POPUP =================

    PopupWindow {
        id: popup

        visible: root.opened

        anchor.item: root
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left

        grabFocus: true

        implicitWidth: 292
        implicitHeight: root.pendingAction === "" ? 260 : 190

        color: "transparent"

        onVisibleChanged: {
            if (!visible) {
                root.opened = false
                root.pendingAction = ""
            }
        }

        Rectangle {
            anchors.fill: parent

            radius: 22
            color: root.background

            border.width: 1
            border.color: root.borderColor

            antialiasing: true

            // ================= MAIN MENU =================

            Column {
                anchors.fill: parent
                anchors.margins: 16

                spacing: 12

                visible: root.pendingAction === ""

                Row {
                    spacing: 10

                    Text {
                        text: "󰐥"
                        color: root.accent

                        font.family: root.iconFont
                        font.pixelSize: 22

                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Power Menu"
                        color: root.foreground

                        font.family: root.iconFont
                        font.pixelSize: 17
                        font.bold: true

                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: root.borderColor
                }

                Grid {
                    width: parent.width
                    columns: 2
                    spacing: 10

                    Repeater {
                        model: [
                            "Lock",
                            "Logout",
                            "Restart",
                            "Shutdown"
                        ]

                        delegate: Rectangle {
                            id: actionCard

                            required property string modelData

                            width: (parent.width - 10) / 2
                            height: 78
                            radius: 15

                            color: cardMouse.containsMouse
                                ? root.hoverColor
                                : root.surface

                            border.width: 1

                            border.color: cardMouse.containsMouse
                                ? root.accent
                                : root.borderColor

                            Behavior on color {
                                ColorAnimation {
                                    duration: 180
                                }
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: 5

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter

                                    text: root.actionIcon(
                                        actionCard.modelData
                                    )

                                    color: actionCard.modelData === "Shutdown"
                                        ? root.danger
                                        : root.accent

                                    font.family: root.iconFont
                                    font.pixelSize: 25
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter

                                    text: actionCard.modelData
                                    color: root.foreground

                                    font.family: root.iconFont
                                    font.pixelSize: 13
                                }
                            }

                            MouseArea {
                                id: cardMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (actionCard.modelData === "Lock") {
                                        root.executeAction("Lock")
                                    } else {
                                        root.pendingAction =
                                            actionCard.modelData
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ================= CONFIRMATION =================

            Column {
                anchors.fill: parent
                anchors.margins: 18

                spacing: 12

                visible: root.pendingAction !== ""

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter

                    text: root.actionIcon(root.pendingAction)
                    color: root.danger

                    font.family: root.iconFont
                    font.pixelSize: 28
                }

                Text {
                    width: parent.width

                    text: root.pendingAction + "?"
                    color: root.foreground

                    horizontalAlignment: Text.AlignHCenter

                    font.family: root.iconFont
                    font.pixelSize: 17
                    font.bold: true
                }

                Text {
                    width: parent.width

                    text: "Are you sure you want to continue?"
                    color: root.muted

                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap

                    font.family: root.iconFont
                    font.pixelSize: 11
                }

                Row {
                    width: parent.width
                    spacing: 8

                    Repeater {
                        model: ["Cancel", "Confirm"]

                        delegate: Rectangle {
                            id: confirmButton

                            required property string modelData

                            width: (parent.width - 8) / 2
                            height: 34
                            radius: 10

                            color: confirmMouse.containsMouse
                                ? root.hoverColor
                                : modelData === "Confirm"
                                    ? "#653d4a"
                                    : root.surface

                            Text {
                                anchors.centerIn: parent

                                text: confirmButton.modelData
                                color: root.foreground

                                font.family: root.iconFont
                                font.pixelSize: 12
                            }

                            MouseArea {
                                id: confirmMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (confirmButton.modelData === "Cancel") {
                                        root.pendingAction = ""
                                    } else {
                                        root.executeAction(
                                            root.pendingAction
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}