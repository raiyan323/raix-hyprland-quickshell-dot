import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    width: 32
    height: 32

    property int volume: 0
    property bool muted: false

    // Popup visibility controls button selection
    readonly property bool opened: popup.visible

    readonly property string iconFont: "JetBrainsMono Nerd Font"
    readonly property string textFont: "Inter"

    // ================= THEME =================

    readonly property color background: "#ed141923"
    readonly property color surface: "#202735"
    readonly property color hoverColor: "#303b4c"
    readonly property color accent: "#a9bce8"
    readonly property color textColor: "#e5eaf5"
    readonly property color subText: "#a0acc2"
    readonly property color trackColor: "#343e50"

    readonly property string volumeIcon:
        muted ? "󰖁" :
        volume === 0 ? "󰖿" :
        volume < 35 ? "󰕿" :
        volume < 70 ? "󰖀" : "󰕾"

    // ================= FUNCTIONS =================

    function togglePopup() {
        popup.visible = !popup.visible
    }

    function closePopup() {
        popup.visible = false
    }

    function setVolume(value) {
        volume = Math.max(
            0,
            Math.min(100, Math.round(value)
            )
        )

        Quickshell.execDetached([
            "wpctl",
            "set-volume",
            "@DEFAULT_AUDIO_SINK@",
            volume + "%"
        ])
    }

    function toggleMute() {
        Quickshell.execDetached([
            "wpctl",
            "set-mute",
            "@DEFAULT_AUDIO_SINK@",
            "toggle"
        ])

        muted = !muted
    }

    // ================= VOLUME SERVICE =================

    Process {
        id: volumeProcess

        command: [
            "wpctl",
            "get-volume",
            "@DEFAULT_AUDIO_SINK@"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(
                    /Volume:\s*([\d.]+)/
                )

                if (match) {
                    root.volume = Math.round(
                        Number(match[1]) * 100
                    )
                }

                root.muted = text.includes("MUTED")
            }
        }
    }

    Timer {
        interval: 1500
        running: true
        repeat: true

        onTriggered: {
            if (!volumeProcess.running)
                volumeProcess.running = true
        }
    }

    // ================= TOP BAR BUTTON =================

    Rectangle {
        anchors.fill: parent
        radius: 10

        // Selected only while popup is visible
        color: root.opened
            ? root.hoverColor
            : barMouse.containsMouse
              ? Qt.rgba(1, 1, 1, 0.06)
              : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }

        Text {
            anchors.centerIn: parent

            text: root.volumeIcon

            color: root.muted
                ? "#8993a7"
                : root.textColor

            font.family: root.iconFont
            font.pixelSize: 19
        }

        MouseArea {
            id: barMouse

            anchors.fill: parent
            hoverEnabled: true

            cursorShape: Qt.PointingHandCursor

            acceptedButtons:
                Qt.LeftButton | Qt.RightButton

            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) {
                    root.toggleMute()
                } else {
                    root.togglePopup()
                }
            }

            onWheel: wheel => {
                root.setVolume(
                    root.volume +
                    (wheel.angleDelta.y > 0 ? 5 : -5)
                )
            }
        }
    }

    // ================= VOLUME POPUP =================

    PopupWindow {
        id: popup

        visible: false

        anchor.item: root
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left

        grabFocus: true

        implicitWidth: 310
        implicitHeight: 180

        color: "transparent"

        Rectangle {
            anchors.fill: parent

            radius: 22
            color: root.background

            border.width: 1
            border.color: "#354052"

            // ================= HEADER =================

            Rectangle {
                x: 16
                y: 16

                width: 42
                height: 42
                radius: 13

                color: "#293448"

                Text {
                    anchors.centerIn: parent

                    text: root.volumeIcon
                    color: root.accent

                    font.family: root.iconFont
                    font.pixelSize: 23
                }
            }

            Column {
                x: 70
                y: 18
                spacing: 3

                Text {
                    text: "Volume"
                    color: root.textColor

                    font.family: root.textFont
                    font.pixelSize: 16
                    font.bold: true
                }

                Text {
                    text: root.muted
                        ? "Audio muted"
                        : "Audio output"

                    color: root.subText

                    font.family: root.textFont
                    font.pixelSize: 12
                }
            }

            // ================= PERCENTAGE =================

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 16

                y: 22

                width: 60
                height: 30
                radius: 10

                color: root.surface

                Text {
                    anchors.centerIn: parent

                    text: root.volume + "%"
                    color: root.accent

                    font.family: root.textFont
                    font.pixelSize: 14
                    font.bold: true
                }
            }

            // ================= VOLUME SLIDER =================

            Rectangle {
                id: slider

                x: 20
                y: 78

                width: parent.width - 40
                height: 12
                radius: 6

                color: root.trackColor

                Rectangle {
                    id: fill

                    width: parent.width *
                           Math.min(root.volume, 100) / 100

                    height: parent.height
                    radius: 6

                    color: root.muted
                        ? "#68758c"
                        : root.accent
                }

                // ================= SLIDER KNOB =================

                Rectangle {
                    width: 20
                    height: 20
                    radius: 10

                    x: Math.max(
                        -4,
                        Math.min(
                            slider.width - 16,
                            fill.width - 10
                        )
                    )

                    anchors.verticalCenter:
                        parent.verticalCenter

                    color: "#e4ebff"

                    border.width: 2
                    border.color: root.accent
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -8

                    cursorShape: Qt.PointingHandCursor

                    onPressed: mouse => {
                        root.setVolume(
                            (mouse.x - 8) /
                            slider.width * 100
                        )
                    }

                    onPositionChanged: mouse => {
                        if (pressed) {
                            root.setVolume(
                                (mouse.x - 8) /
                                slider.width * 100
                            )
                        }
                    }

                    onWheel: wheel => {
                        root.setVolume(
                            root.volume +
                            (wheel.angleDelta.y > 0 ? 5 : -5)
                        )
                    }
                }
            }

            // ================= MUTE BUTTON =================

            Rectangle {
                x: 16
                y: 115

                width: parent.width - 32
                height: 48
                radius: 14

                color: muteMouse.containsMouse
                    ? root.hoverColor
                    : root.surface

                border.width: 1
                border.color: "#354052"

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        anchors.verticalCenter:
                            parent.verticalCenter

                        text: root.muted
                            ? "󰖁"
                            : "󰕾"

                        color: root.accent

                        font.family: root.iconFont
                        font.pixelSize: 19
                    }

                    Text {
                        anchors.verticalCenter:
                            parent.verticalCenter

                        text: root.muted
                            ? "Unmute audio"
                            : "Mute audio"

                        color: root.textColor

                        font.family: root.textFont
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }
                }

                MouseArea {
                    id: muteMouse

                    anchors.fill: parent
                    hoverEnabled: true

                    cursorShape: Qt.PointingHandCursor

                    onClicked: root.toggleMute()
                }
            }
        }
    }
}