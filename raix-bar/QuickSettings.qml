import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PopupWindow {
    id: qs

    required property var bar

    implicitWidth: 370
    implicitHeight: content.implicitHeight + 36

    anchor.window: bar
    anchor.rect.x: Math.max(0, bar.width - implicitWidth - 12)
    anchor.rect.y: bar.height + 6
    anchor.rect.width: 1
    anchor.rect.height: 1

    grabFocus: true
    color: "transparent"

    readonly property color bg: "#f21b202c"
    readonly property color surface: "#252d3b"
    readonly property color hover: "#354052"
    readonly property color active: "#a9bce8"
    readonly property color fg: "#e5eaf5"
    readonly property color muted: "#a0acc2"
    readonly property color borderColor: "#354052"
    readonly property color track: "#3c4659"
    readonly property color danger: "#e58b91"

    readonly property string textFont: "Inter"
    readonly property string iconFont: "JetBrainsMono Nerd Font"

    property bool wifiOn: false
    property bool btOn: false
    property bool mutedAudio: false
    property real volume: 0
    property real brightness: 0

    property bool confirming: false
    property string confirmTitle: ""
    property string confirmIcon: ""
    property var confirmArgs: []

    function run(args) {
        Quickshell.execDetached(args)
    }

    function refresh() {
        if (!wifi.running) wifi.running = true
        if (!bluetooth.running) bluetooth.running = true
        if (!audio.running) audio.running = true
        if (!light.running) light.running = true
    }

    function toggleWifi() {
        run(["nmcli", "radio", "wifi", wifiOn ? "off" : "on"])
        wifiOn = !wifiOn
    }

    function toggleBluetooth() {
        run(["bluetoothctl", "power", btOn ? "off" : "on"])
        btOn = !btOn
    }

    function toggleMute() {
        run(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
        mutedAudio = !mutedAudio
    }

    function setVolume(v) {
        volume = Math.max(0, Math.min(1, v))
        run([
            "wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@",
            Math.round(volume * 100) + "%"
        ])
    }

    function setBrightness(v) {
        brightness = Math.max(0.01, Math.min(1, v))
        run(["brightnessctl", "set", Math.round(brightness * 100) + "%"])
    }

    function powerAction(title, symbol, args) {
        confirmTitle = title
        confirmIcon = symbol
        confirmArgs = args
        confirming = true
    }

    function executePower() {
        const args = confirmArgs
        confirming = false
        visible = false
        if (args.length > 0) run(args)
    }

    onVisibleChanged: {
        if (visible) {
            confirming = false
            refresh()
        }
    }

    Process {
        id: wifi
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: qs.wifiOn = text.trim() === "enabled"
        }
    }

    Process {
        id: bluetooth
        command: ["bluetoothctl", "show"]
        stdout: StdioCollector {
            onStreamFinished: qs.btOn = text.includes("Powered: yes")
        }
    }

    Process {
        id: audio
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/Volume:\s*([\d.]+)/)
                if (match) qs.volume = Number(match[1])
                qs.mutedAudio = text.includes("MUTED")
            }
        }
    }

    Process {
        id: light
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/(\d+)%/)
                if (match) qs.brightness = Number(match[1]) / 100
            }
        }
    }

    Timer {
        interval: 3000
        running: qs.visible
        repeat: true
        onTriggered: qs.refresh()
    }

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: qs.bg
        border.width: 1
        border.color: qs.borderColor

        ColumnLayout {
            id: content
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 18
            }
            spacing: 14
            visible: !qs.confirming

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "󰒓"
                    color: qs.active
                    font.family: qs.iconFont
                    font.pixelSize: 24
                }

                Text {
                    Layout.fillWidth: true
                    text: "Quick Settings"
                    color: qs.fg
                    font.family: qs.textFont
                    font.pixelSize: 19
                    font.weight: Font.DemiBold
                }

                Text {
                    text: "󰅖"
                    color: qs.muted
                    font.family: qs.iconFont
                    font.pixelSize: 20

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: qs.visible = false
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 10
                rowSpacing: 10

                ToggleCard {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 150
                    Layout.preferredHeight: 64
                    symbol: qs.wifiOn ? "󰖩" : "󰖪"
                    label: "Wi-Fi"
                    checked: qs.wifiOn
                    activeColor: qs.active
                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.fg
                    onToggled: qs.toggleWifi()
                }

                ToggleCard {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 150
                    Layout.preferredHeight: 64
                    symbol: qs.btOn ? "󰂯" : "󰂲"
                    label: "Bluetooth"
                    checked: qs.btOn
                    activeColor: qs.active
                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.fg
                    onToggled: qs.toggleBluetooth()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: "Sound"
                    color: qs.muted
                    font.family: qs.textFont
                }
                Text {
                    text: qs.mutedAudio ? "Muted" : Math.round(qs.volume * 100) + "%"
                    color: qs.active
                    font.family: qs.textFont
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                radius: 18
                color: qs.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Text {
                        text: qs.mutedAudio ? "󰖁" : "󰕾"
                        color: qs.active
                        font.family: qs.iconFont
                        font.pixelSize: 23

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: qs.toggleMute()
                        }
                    }

                    SliderBar {
                        Layout.fillWidth: true
                        value: qs.mutedAudio ? 0 : qs.volume
                        activeColor: qs.active
                        trackColor: qs.track
                        onMoved: function(v) { qs.setVolume(v) }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: "Brightness"
                    color: qs.muted
                    font.family: qs.textFont
                }
                Text {
                    text: Math.round(qs.brightness * 100) + "%"
                    color: qs.active
                    font.family: qs.textFont
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                radius: 18
                color: qs.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Text {
                        text: "󰃠"
                        color: qs.active
                        font.family: qs.iconFont
                        font.pixelSize: 23
                    }

                    SliderBar {
                        Layout.fillWidth: true
                        value: qs.brightness
                        activeColor: qs.active
                        trackColor: qs.track
                        onMoved: function(v) { qs.setBrightness(v) }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: qs.borderColor
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                PowerButton {
                    symbol: "󰌾"
                    label: "Lock"
                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.fg
                    onTriggered: {
                        qs.visible = false
                        qs.run(["qs", "-c", "raix-lock"])
                    }
                }

                PowerButton {
                    symbol: "󰍃"
                    label: "Logout"
                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.fg
                    onTriggered: qs.powerAction(
                        "Logout", "󰍃", ["hyprctl", "dispatch", "exit"]
                    )
                }

                PowerButton {
                    symbol: "󰜉"
                    label: "Restart"
                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.fg
                    onTriggered: qs.powerAction(
                        "Restart", "󰜉", ["systemctl", "reboot"]
                    )
                }

                PowerButton {
                    symbol: "󰐥"
                    label: "Power"
                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.danger
                    onTriggered: qs.powerAction(
                        "Shutdown", "󰐥", ["systemctl", "poweroff"]
                    )
                }
            }
        }

        ColumnLayout {
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 18
            }
            spacing: 14
            visible: qs.confirming

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: qs.confirmIcon
                color: qs.danger
                font.family: qs.iconFont
                font.pixelSize: 30
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: qs.confirmTitle + "?"
                color: qs.fg
                font.family: qs.textFont
                font.pixelSize: 21
                font.weight: Font.DemiBold
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "Are you sure you want to continue?"
                color: qs.muted
                font.family: qs.textFont
            }

            RowLayout {
                Layout.fillWidth: true

                PowerButton {
                    label: "Cancel"
                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.fg
                    onTriggered: qs.confirming = false
                }

                PowerButton {
                    label: "Confirm"
                    surfaceColor: qs.danger
                    hoverColor: "#f1a0a5"
                    textColor: "#241b22"
                    onTriggered: qs.executePower()
                }
            }
        }
    }
}