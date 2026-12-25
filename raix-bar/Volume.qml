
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

    readonly property bool opened: popup.visible

    readonly property string iconFont: "JetBrainsMono Nerd Font"
    readonly property string textFont:
        settings.popupFontFamily || "Inter"

    // ================= SETTINGS =================

    property string configPath:
        Quickshell.env("HOME") +
        "/.config/quickshell/raix-settings/system.json"

    property var defaults: ({
        popupBackground: "#171b22",
        popupOpacity: 0.92,
        popupSurface: "#222a34",
        popupHover: "#303b49",
        popupBorderColor: "#454d59",
        popupForeground: "#e4e8ef",
        popupMuted: "#aab2be",
        popupAccent: "#aabccc",
        popupRadius: 22,
        popupBorderWidth: 1,
        popupWidth: 360,
        popupButtonRadius: 14,
        popupButtonHeight: 62,
        popupFontFamily: "Inter",
        popupFontSize: 13,
        popupIconSize: 22
    })

    property var settings: defaults

    function loadSettings() {
        try {
            var parsed = JSON.parse(settingsFile.text())
            settings = Object.assign({}, defaults, parsed)
        } catch (error) {
            settings = defaults
        }
    }

    FileView {
        id: settingsFile

        path: root.configPath
        watchChanges: true

        onLoaded: root.loadSettings()
        onFileChanged: reload()
    }

    // ================= THEME =================

    readonly property color backgroundColor: {
        var c = Qt.color(
            settings.popupBackground || defaults.popupBackground
        )

        var opacity = Math.max(
            0,
            Math.min(
                1,
                Number(settings.popupOpacity ?? defaults.popupOpacity)
            )
        )

        return Qt.rgba(
            c.r,
            c.g,
            c.b,
            c.a * opacity
        )
    }

    readonly property color surface:
        settings.popupSurface || defaults.popupSurface

    readonly property color hoverColor:
        settings.popupHover || defaults.popupHover

    readonly property color borderColor:
        settings.popupBorderColor || defaults.popupBorderColor

    readonly property color accent:
        settings.popupAccent || defaults.popupAccent

    readonly property color textColor:
        settings.popupForeground || defaults.popupForeground

    readonly property color subText:
        settings.popupMuted || defaults.popupMuted

    readonly property color trackColor: "#343e50"

    readonly property int popupRadius:
        Math.max(0, Number(settings.popupRadius ?? defaults.popupRadius))

    readonly property int popupFontSize:
        Math.max(8, Number(settings.popupFontSize ?? defaults.popupFontSize))

    readonly property int popupIconSize:
        Math.max(12, Number(settings.popupIconSize ?? defaults.popupIconSize))

    readonly property int popupBorderWidth:
        Math.max(0, Number(settings.popupBorderWidth ?? defaults.popupBorderWidth))

    readonly property int popupWidth:
        Math.max(
            280,
            Math.min(
                600,
                Number(settings.popupWidth ?? 310)
            )
        )

    readonly property int buttonRadius:
        Math.max(0, Number(settings.popupButtonRadius ?? defaults.popupButtonRadius))

    readonly property int buttonHeight:
        Math.max(30, Number(settings.popupButtonHeight ?? defaults.popupButtonHeight))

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
            Math.min(100, Math.round(value))
        )

        Quickshell.execDetached([
            "wpctl",
            "set-volume",
            "@DEFAULT_AUDIO_SINK@",
            volume + "%"
        ])

        refreshTimer.restart()
    }

    function toggleMute() {
        Quickshell.execDetached([
            "wpctl",
            "set-mute",
            "@DEFAULT_AUDIO_SINK@",
            "toggle"
        ])

        refreshTimer.restart()
    }

    function refreshVolume() {
        if (!volumeProcess.running)
            volumeProcess.running = true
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
                const match = text.match(/Volume:\s*([\d.]+)/)

                if (match)
                    root.volume = Math.round(
                        Number(match[1]) * 100
                    )

                root.muted = text.includes("MUTED")
            }
        }
    }

    Timer {
        id: refreshTimer

        interval: 300
        repeat: false

        onTriggered: root.refreshVolume()
    }

    Timer {
        interval: 1500
        running: true
        repeat: true

        onTriggered: root.refreshVolume()
    }

    // ================= TOP BAR BUTTON =================

    Rectangle {
        anchors.fill: parent
        radius: 10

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

            acceptedButtons: Qt.LeftButton | Qt.RightButton

            onClicked: mouse => {
                if (mouse.button === Qt.RightButton)
                    root.toggleMute()
                else
                    root.togglePopup()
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

        // Native outside-click dismissal
        grabFocus: true

        implicitWidth: root.popupWidth
        implicitHeight: 180

        color: "transparent"

        onVisibleChanged: {
            if (visible)
                root.refreshVolume()
        }

        Rectangle {
            anchors.fill: parent

            radius: root.popupRadius
            color: root.backgroundColor

            border.width: root.popupBorderWidth
            border.color: root.borderColor

            antialiasing: true

            // ================= HEADER =================

            Rectangle {
                x: 16
                y: 16

                width: 42
                height: 42
                radius: root.buttonRadius

                color: root.surface

                Text {
                    anchors.centerIn: parent

                    text: root.volumeIcon
                    color: root.accent

                    font.family: root.iconFont
                    font.pixelSize: root.popupIconSize + 1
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
                    font.pixelSize: root.popupFontSize + 3
                    font.bold: true
                }

                Text {
                    text: root.muted
                        ? "Audio muted"
                        : "Audio output"

                    color: root.subText

                    font.family: root.textFont
                    font.pixelSize: root.popupFontSize - 1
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
                    font.pixelSize: root.popupFontSize + 1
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

                    width: slider.width *
                        Math.min(root.volume, 100) / 100

                    height: parent.height
                    radius: 6

                    color: root.muted
                        ? "#68758c"
                        : root.accent
                }

                // Slider knob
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

                    anchors.verticalCenter: parent.verticalCenter

                    color: "#e4ebff"

                    border.width: 2
                    border.color: root.accent
                }

                MouseArea {
                    x: -8
                    y: -8

                    width: parent.width + 16
                    height: parent.height + 16

                    cursorShape: Qt.PointingHandCursor

                    function updateVolume(mouseX) {
                        root.setVolume(
                            ((mouseX - 8) / slider.width) * 100
                        )
                    }

                    onPressed: mouse => updateVolume(mouse.x)

                    onPositionChanged: mouse => {
                        if (pressed)
                            updateVolume(mouse.x)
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
                id: muteButton

                x: 16
                y: 115

                width: parent.width - 32
                height: root.buttonHeight

                radius: root.buttonRadius

                color: muteMouse.containsMouse
                    ? root.hoverColor
                    : root.surface

                border.width: root.popupBorderWidth
                border.color: root.borderColor

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }

                Row {
                    anchors.centerIn: parent

                    spacing: 10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter

                        text: root.muted ? "󰖁" : "󰕾"

                        color: root.accent

                        font.family: root.iconFont
                        font.pixelSize: root.popupIconSize
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter

                        text: root.muted
                            ? "Unmute audio"
                            : "Mute audio"

                        color: root.textColor

                        font.family: root.textFont
                        font.pixelSize: root.popupFontSize + 1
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
