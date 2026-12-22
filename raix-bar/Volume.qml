import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    width: 24
    height: 28

    property int volume: 0
    property bool muted: false
    property bool opened: false

    readonly property string iconFont: "JetBrainsMono Nerd Font"

    function setVolume(value) {
        volume = Math.max(0, Math.min(100, Math.round(value)))

        Quickshell.execDetached([
            "wpctl", "set-volume",
            "@DEFAULT_AUDIO_SINK@", volume + "%"
        ])
    }

    function toggleMute() {
        Quickshell.execDetached([
            "wpctl", "set-mute",
            "@DEFAULT_AUDIO_SINK@", "toggle"
        ])

        muted = !muted
    }

    Process {
        id: volumeProcess

        command: [
            "wpctl", "get-volume",
            "@DEFAULT_AUDIO_SINK@"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/Volume:\s*([\d.]+)/)

                if (match)
                    root.volume = Math.round(Number(match[1]) * 100)

                root.muted = text.includes("MUTED")
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true

        onTriggered: {
            if (!volumeProcess.running)
                volumeProcess.running = true
        }
    }

    Text {
        anchors.centerIn: parent

        text: root.muted ? "󰖁" :
              root.volume > 60 ? "󰕾" :
              root.volume > 0 ? "󰖀" : "󰕿"

        color: "#ffffff"
        font.family: root.iconFont
        font.pixelSize: 18
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                root.toggleMute()
            else
                root.opened = !root.opened
        }

        onWheel: wheel => {
            root.setVolume(
                root.volume + (wheel.angleDelta.y > 0 ? 5 : -5)
            )
        }
    }

    PopupWindow {
        id: popup

        visible: root.opened

        anchor.item: root

anchor.edges: Edges.Bottom | Edges.Right
anchor.gravity: Edges.Bottom | Edges.Left

grabFocus: true

        implicitWidth: 280
        implicitHeight: 150

        color: "transparent"

        Rectangle {
            anchors.fill: parent

            radius: 18
            color: "#f21b202c"
            border.width: 0

            Text {
                x: 16
                y: 15

                text: "󰕾  Volume"
                color: "#ffffff"
                font.family: root.iconFont
                font.pixelSize: 16
                font.bold: true
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 16
                y: 15

                text: root.volume + "%"
                color: "#b9c9e8"
                font.family: root.iconFont
                font.pixelSize: 15
            }

            Rectangle {
                id: slider

                x: 16
                y: 52

                width: parent.width - 32
                height: 12
                radius: 6

                color: "#353d50"

                Rectangle {
                    width: parent.width * Math.min(root.volume, 100) / 100
                    height: parent.height
                    radius: 6

                    color: root.muted ? "#697386" : "#a9bce8"
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -5

                    cursorShape: Qt.PointingHandCursor

                    onPressed: mouse => {
                        root.setVolume(mouse.x / width * 100)
                    }

                    onPositionChanged: mouse => {
                        if (pressed)
                            root.setVolume(mouse.x / width * 100)
                    }
                }
            }

            Rectangle {
                x: 16
                y: 87

                width: parent.width - 32
                height: 44
                radius: 12

                color: muteArea.containsMouse
                       ? "#394357" : "#293143"

                Text {
                    anchors.centerIn: parent

                    text: root.muted ? "󰖁  Unmute" : "󰕾  Mute"
                    color: "#e5eaf5"
                    font.family: root.iconFont
                    font.pixelSize: 14
                }

                MouseArea {
                    id: muteArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: root.toggleMute()
                }
            }
        }
    }
}