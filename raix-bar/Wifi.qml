import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    width: 24
    height: 28

    property bool wifiEnabled: false
    property bool opened: false

    readonly property string iconFont: "JetBrainsMono Nerd Font"

    function toggleWifi() {
        Quickshell.execDetached([
            "nmcli", "radio", "wifi",
            wifiEnabled ? "off" : "on"
        ])

        wifiEnabled = !wifiEnabled
    }

    Process {
        id: wifiProcess

        command: ["nmcli", "radio", "wifi"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.wifiEnabled = text.trim() === "enabled"
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true

        onTriggered: {
            if (!wifiProcess.running)
                wifiProcess.running = true
        }
    }

    Text {
        anchors.centerIn: parent

        text: root.wifiEnabled ? "󰖩" : "󰖪"
        color: root.wifiEnabled ? "#ffffff" : "#808899"

        font.family: root.iconFont
        font.pixelSize: 18
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: root.opened = !root.opened
    }

    PopupWindow {
        id: popup

        visible: root.opened

       anchor.item: root

anchor.edges: Edges.Bottom | Edges.Right
anchor.gravity: Edges.Bottom | Edges.Left

grabFocus: true

        implicitWidth: 260
        implicitHeight: 128

        color: "transparent"

        Rectangle {
            anchors.fill: parent

            radius: 18
            color: "#f21b202c"

            Text {
                x: 16
                y: 15

                text: "󰖩  Wi-Fi"
                color: "#ffffff"
                font.family: root.iconFont
                font.pixelSize: 16
                font.bold: true
            }

            Rectangle {
                x: 16
                y: 52

                width: parent.width - 32
                height: 56
                radius: 14

                color: root.wifiEnabled
                       ? "#354563" : "#293143"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter

                    text: root.wifiEnabled ? "Wi-Fi On" : "Wi-Fi Off"
                    color: "#e5eaf5"

                    font.family: root.iconFont
                    font.pixelSize: 14
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter

                    width: 40
                    height: 22
                    radius: 11

                    color: root.wifiEnabled ? "#a9bce8" : "#596174"

                    Rectangle {
                        x: root.wifiEnabled ? 20 : 3
                        anchors.verticalCenter: parent.verticalCenter

                        width: 16
                        height: 16
                        radius: 8

                        color: "#ffffff"

                        Behavior on x {
                            NumberAnimation {
                                duration: 160
                            }
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: root.toggleWifi()
                }
            }
        }
    }
}