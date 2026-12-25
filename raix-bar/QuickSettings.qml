
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

PopupWindow {
    id: qs

    required property var bar

    implicitWidth: popupWidth
    implicitHeight:
        (confirming ? confirmBox.implicitHeight : content.implicitHeight) + 36

    anchor.window: bar
    anchor.rect.x: Math.max(0, bar.width - implicitWidth)
    anchor.rect.y: bar.height + 6
    anchor.rect.width: 1
    anchor.rect.height: 1

    // Native outside-click dismissal
    grabFocus: true
    color: "transparent"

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
            const parsed = JSON.parse(settingsFile.text())
            settings = Object.assign({}, defaults, parsed)
        } catch (error) {
            settings = defaults
        }
    }

    FileView {
        id: settingsFile
        path: qs.configPath
        watchChanges: true

        onLoaded: qs.loadSettings()
        onFileChanged: reload()
    }

    // ================= THEME =================

    readonly property color bg: {
        const c = Qt.color(
            settings.popupBackground || defaults.popupBackground
        )

        const opacity = Math.max(
            0,
            Math.min(
                1,
                Number(settings.popupOpacity ?? defaults.popupOpacity)
            )
        )

        return Qt.rgba(c.r, c.g, c.b, c.a * opacity)
    }

    readonly property color surface:
        settings.popupSurface || defaults.popupSurface

    readonly property color hover:
        settings.popupHover || defaults.popupHover

    readonly property color active:
        settings.popupAccent || defaults.popupAccent

    readonly property color fg:
        settings.popupForeground || defaults.popupForeground

    readonly property color muted:
        settings.popupMuted || defaults.popupMuted

    readonly property color line:
        settings.popupBorderColor || defaults.popupBorderColor

    readonly property color danger: "#ed8796"

    readonly property string uiFont:
        settings.popupFontFamily || "Inter"

    readonly property string iconFont:
        "JetBrainsMono Nerd Font"

    readonly property int popupWidth:
        Math.max(280, Math.min(600,
            Number(settings.popupWidth ?? defaults.popupWidth)))

    readonly property int popupRadius:
        Math.max(0, Number(settings.popupRadius ?? defaults.popupRadius))

    readonly property int popupBorderWidth:
        Math.max(0, Number(settings.popupBorderWidth ?? defaults.popupBorderWidth))

    readonly property int fontSize:
        Math.max(8, Number(settings.popupFontSize ?? defaults.popupFontSize))

    readonly property int iconSize:
        Math.max(12, Number(settings.popupIconSize ?? defaults.popupIconSize))

    readonly property int buttonRadius:
        Math.max(0, Number(settings.popupButtonRadius ?? defaults.popupButtonRadius))

    readonly property int buttonHeight:
        Math.max(30, Number(settings.popupButtonHeight ?? defaults.popupButtonHeight))

    // ================= STATE =================

    property bool wifiOn: false
    property bool btOn: false
    property bool mutedAudio: false
    property bool hasBacklight: false

    property real volume: 0
    property real brightness: 0

    property bool confirming: false
    property string confirmTitle: ""
    property string confirmIcon: ""
    property var confirmArgs: []

    // ================= FUNCTIONS =================

    function run(args) {
        Quickshell.execDetached(args)
    }

    function closePopup() {
        confirming = false
        visible = false
    }

    function refresh() {
        if (!wifi.running)
            wifi.running = true

        if (!bluetooth.running)
            bluetooth.running = true

        if (!audio.running)
            audio.running = true

        if (!light.running)
            light.running = true
    }

    function toggleWifi() {
        run([
            "nmcli",
            "radio",
            "wifi",
            wifiOn ? "off" : "on"
        ])

        wifiOn = !wifiOn
        wifi.running = true
    }

    function toggleBluetooth() {
        run([
            "bash",
            "-c",
            btOn
                ? "bluetoothctl power off"
                : "rfkill unblock bluetooth; bluetoothctl power on"
        ])

        btOn = !btOn
        bluetooth.running = true
    }

    function toggleMute() {
        run([
            "wpctl",
            "set-mute",
            "@DEFAULT_AUDIO_SINK@",
            "toggle"
        ])

        audio.running = true
    }

    function setVolume(v) {
        volume = Math.max(0, Math.min(1, v))

        if (mutedAudio) {
            run([
                "wpctl",
                "set-mute",
                "@DEFAULT_AUDIO_SINK@",
                "0"
            ])

            mutedAudio = false
        }

        run([
            "wpctl",
            "set-volume",
            "@DEFAULT_AUDIO_SINK@",
            Math.round(volume * 100) + "%"
        ])

        audio.running = true
    }

    function setBrightness(v) {
        brightness = Math.max(0.01, Math.min(1, v))

        run([
            "brightnessctl",
            "-c",
            "backlight",
            "set",
            Math.round(brightness * 100) + "%"
        ])

        light.running = true
    }

    function powerAction(title, symbol, args) {
        confirmTitle = title
        confirmIcon = symbol
        confirmArgs = args
        confirming = true
    }

    function executePower() {
        const args = confirmArgs

        closePopup()

        if (args.length > 0)
            run(args)
    }

    onVisibleChanged: {
        if (visible) {
            confirming = false
            refresh()
        }
    }

    // ================= SYSTEM PROCESSES =================

    Process {
        id: wifi
        command: ["nmcli", "radio", "wifi"]

        stdout: StdioCollector {
            onStreamFinished: {
                qs.wifiOn = text.trim() === "enabled"
            }
        }
    }

    Process {
        id: bluetooth
        command: ["bluetoothctl", "show"]

        stdout: StdioCollector {
            onStreamFinished: {
                qs.btOn = text.includes("Powered: yes")
            }
        }
    }

    Process {
        id: audio

        command: [
            "wpctl",
            "get-volume",
            "@DEFAULT_AUDIO_SINK@"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/Volume:\s*([\d.]+)/)

                if (match)
                    qs.volume = Math.min(1, Number(match[1]))

                qs.mutedAudio = text.includes("MUTED")
            }
        }
    }

    Process {
        id: light

        command: [
            "brightnessctl",
            "-c",
            "backlight",
            "-m"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/(\d+)%/)

                qs.hasBacklight = match !== null

                if (match)
                    qs.brightness = Number(match[1]) / 100
            }
        }
    }

    Timer {
        interval: 3000
        running: qs.visible
        repeat: true

        onTriggered: qs.refresh()
    }

    // ================= POPUP BACKGROUND =================

    Rectangle {
        anchors.fill: parent

        radius: qs.popupRadius
        color: qs.bg

        border.width: qs.popupBorderWidth
        border.color: qs.line

        antialiasing: true

        // ================= MAIN CONTENT =================

        ColumnLayout {
            id: content

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 18
            }

            spacing: 12
            visible: !qs.confirming

            // HEADER

            RowLayout {
                spacing: 10

                Text {
                    text: "󰒓"
                    color: qs.fg
                    font.family: qs.iconFont
                    font.pixelSize: qs.iconSize
                }

                Text {
                    Layout.fillWidth: true
                    text: "Quick Settings"
                    color: qs.fg

                    font.family: qs.uiFont
                    font.pixelSize: qs.fontSize + 2
                    font.weight: Font.DemiBold
                }

                Text {
                    text: "󰅖"
                    color: qs.muted

                    font.family: qs.iconFont
                    font.pixelSize: qs.iconSize - 2

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6

                        cursorShape: Qt.PointingHandCursor
                        onClicked: qs.closePopup()
                    }
                }
            }

            // WIFI AND BLUETOOTH

            RowLayout {
                spacing: 10

                ToggleCard {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 150
                    Layout.preferredHeight: qs.buttonHeight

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
                    Layout.preferredHeight: qs.buttonHeight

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

            // SOUND HEADER

            RowLayout {
                Text {
                    Layout.fillWidth: true
                    text: "Sound"
                    color: qs.muted

                    font.family: qs.uiFont
                    font.pixelSize: qs.fontSize
                }

                Text {
                    text: qs.mutedAudio
                        ? "Muted"
                        : Math.round(qs.volume * 100) + "%"

                    color: qs.fg

                    font.family: qs.uiFont
                    font.pixelSize: qs.fontSize
                }
            }

            // SOUND SLIDER

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 46

                radius: 23
                color: qs.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Text {
                        text: qs.mutedAudio ? "󰖁" : "󰕾"
                        color: qs.fg

                        font.family: qs.iconFont
                        font.pixelSize: qs.iconSize - 2

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -6

                            cursorShape: Qt.PointingHandCursor
                            onClicked: qs.toggleMute()
                        }
                    }

                    SliderBar {
                        Layout.fillWidth: true

                        value: qs.mutedAudio ? 0 : qs.volume
                        activeColor: qs.active
                        trackColor: qs.line

                        onMoved: function(v) {
                            qs.setVolume(v)
                        }
                    }
                }
            }

            // BRIGHTNESS HEADER

            RowLayout {
                visible: qs.hasBacklight

                Text {
                    Layout.fillWidth: true
                    text: "Brightness"
                    color: qs.muted

                    font.family: qs.uiFont
                    font.pixelSize: qs.fontSize
                }

                Text {
                    text: Math.round(qs.brightness * 100) + "%"
                    color: qs.fg

                    font.family: qs.uiFont
                    font.pixelSize: qs.fontSize
                }
            }

            // BRIGHTNESS SLIDER

            Rectangle {
                visible: qs.hasBacklight

                Layout.fillWidth: true
                Layout.preferredHeight: 46

                radius: 23
                color: qs.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Text {
                        text: "󰃠"
                        color: qs.fg

                        font.family: qs.iconFont
                        font.pixelSize: qs.iconSize - 2
                    }

                    SliderBar {
                        Layout.fillWidth: true

                        value: qs.brightness
                        activeColor: qs.active
                        trackColor: qs.line

                        onMoved: function(v) {
                            qs.setBrightness(v)
                        }
                    }
                }
            }

            // DIVIDER

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: qs.line
            }

            // POWER ACTIONS

            RowLayout {
                spacing: 8

                PowerButton {
                    symbol: "󰌾"
                    label: "Lock"

                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.fg

                    onTriggered: {
                        qs.closePopup()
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
                        "Logout",
                        "󰍃",
                        ["hyprctl", "dispatch", "exit"]
                    )
                }

                PowerButton {
                    symbol: "󰜉"
                    label: "Restart"

                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.fg

                    onTriggered: qs.powerAction(
                        "Restart",
                        "󰜉",
                        ["systemctl", "reboot"]
                    )
                }

                PowerButton {
                    symbol: "󰐥"
                    label: "Power"

                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.danger

                    onTriggered: qs.powerAction(
                        "Shutdown",
                        "󰐥",
                        ["systemctl", "poweroff"]
                    )
                }
            }
        }

        // ================= CONFIRMATION =================

        ColumnLayout {
            id: confirmBox

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 18
            }

            spacing: 12
            visible: qs.confirming

            Text {
                Layout.alignment: Qt.AlignHCenter

                text: qs.confirmIcon
                color: qs.danger

                font.family: qs.iconFont
                font.pixelSize: qs.iconSize + 8
            }

            Text {
                Layout.alignment: Qt.AlignHCenter

                text: qs.confirmTitle + "?"
                color: qs.fg

                font.family: qs.uiFont
                font.pixelSize: qs.fontSize + 5
                font.weight: Font.DemiBold
            }

            Text {
                Layout.alignment: Qt.AlignHCenter

                text: "Are you sure?"
                color: qs.muted

                font.family: qs.uiFont
                font.pixelSize: qs.fontSize
            }

            RowLayout {
                spacing: 8

                PowerButton {
                    Layout.fillWidth: true
                    Layout.preferredHeight: qs.buttonHeight

                    label: "Cancel"

                    surfaceColor: qs.surface
                    hoverColor: qs.hover
                    textColor: qs.fg

                    onTriggered: qs.confirming = false
                }

                PowerButton {
                    Layout.fillWidth: true
                    Layout.preferredHeight: qs.buttonHeight

                    label: "Confirm"

                    surfaceColor: qs.danger
                    hoverColor: "#ffaaaa"
                    textColor: "#1a1a1a"

                    onTriggered: qs.executePower()
                }
            }
        }
    }
}
