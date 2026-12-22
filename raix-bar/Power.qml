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

    function executeAction(action) {
        opened = false
        pendingAction = ""

        switch (action) {
        case "Lock":
            Quickshell.execDetached(["hyprlock"])
            break

        case "Logout":
            Quickshell.execDetached(["hyprctl", "dispatch", "exit"])
            break

        case "Restart":
            Quickshell.execDetached(["systemctl", "reboot"])
            break

        case "Shutdown":
            Quickshell.execDetached(["systemctl", "poweroff"])
            break
        }
    }

    Text {
        anchors.centerIn: parent

        text: "⏻"
        color: "#ffffff"

        font.family: root.iconFont
        font.pixelSize: 19
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            root.pendingAction = ""
            root.opened = !root.opened
        }
    }

    PopupWindow {
        id: popup

        visible: root.opened

       anchor.item: root

anchor.edges: Edges.Bottom | Edges.Right
anchor.gravity: Edges.Bottom | Edges.Left

grabFocus: true

        implicitWidth: 240
        implicitHeight: root.pendingAction === "" ? 280 : 160

        color: "transparent"

        Rectangle {
            anchors.fill: parent

            radius: 18
            color: "#f21b202c"

            Column {
                anchors.fill: parent
                anchors.margins: 16

                spacing: 8

                Text {
                    text: root.pendingAction === ""
                          ? "Power Menu"
                          : "Confirm " + root.pendingAction + "?"

                    color: "#ffffff"
                    font.family: root.iconFont
                    font.pixelSize: 16
                    font.bold: true

                    bottomPadding: 6
                }

                Repeater {
                    model: root.pendingAction === ""
                           ? ["Lock", "Logout", "Restart", "Shutdown"]
                           : ["Confirm", "Cancel"]

                    delegate: Rectangle {
                        id: actionButton

                        required property string modelData

                        width: parent.width
                        height: 42
                        radius: 11

                        color: actionArea.containsMouse
                               ? "#394357"
                               : modelData === "Shutdown" ||
                                 modelData === "Confirm"
                                 ? "#49313c" : "#293143"

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter

                            text: {
                                switch (actionButton.modelData) {
                                case "Lock": return "󰌾   Lock"
                                case "Logout": return "󰍃   Logout"
                                case "Restart": return "󰜉   Restart"
                                case "Shutdown": return "⏻   Shutdown"
                                default: return actionButton.modelData
                                }
                            }

                            color: "#e5eaf5"
                            font.family: root.iconFont
                            font.pixelSize: 14
                        }

                        MouseArea {
                            id: actionArea

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                const action = actionButton.modelData

                                if (action === "Cancel")
                                    root.pendingAction = ""
                                else if (action === "Confirm")
                                    root.executeAction(root.pendingAction)
                                else if (action === "Lock")
                                    root.executeAction(action)
                                else
                                    root.pendingAction = action
                            }
                        }
                    }
                }
            }
        }
    }
}