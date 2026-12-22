import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

PopupWindow {
    id: qs

    required property var bar

    implicitWidth: 340
    implicitHeight: content.implicitHeight + 32

    anchor.window: bar
    anchor.rect.x: bar.width - 350
    anchor.rect.y: bar.height + 5
    anchor.rect.width: 1
    anchor.rect.height: 1

    grabFocus: true
    color: "transparent"

    property color bg: "#f21b202b"
    property color surface: "#303747"
    property color active: "#a7b9e8"
    property color fg: "#f0f1f7"
    property color muted: "#a2a8ba"

    property bool wifiOn: false
    property bool btOn: false
    property bool mutedAudio: false
    property real volume: 0.5
    property real brightness: 0.5

    function run(cmd) {
        action.command = ["sh", "-c", cmd]
        action.running = true
    }

    Process {
        id: action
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
                let match = text.match(/Volume:\s*([\d.]+)/)
                if (match) qs.volume = Number(match[1])
                qs.mutedAudio = text.includes("[MUTED]")
            }
        }
    }

    Process {
        id: light
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                let match = text.match(/(\d+)%/)
                if (match) qs.brightness = Number(match[1]) / 100
            }
        }
    }

    onVisibleChanged: {
        if (visible) {
            wifi.running = true
            bluetooth.running = true
            audio.running = true
            light.running = true
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: qs.bg

        ColumnLayout {
            id: content
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 16
            }
            spacing: 12

            Text {
                text: "Quick Settings"
                color: qs.fg
                font.pixelSize: 19
                font.weight: Font.DemiBold
                font.family: "Inter"
            }

            GridLayout {
                columns: 2
                columnSpacing: 8
                rowSpacing: 8
                Layout.fillWidth: true

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    radius: 18
                    color: qs.wifiOn ? qs.active : qs.surface

                    Text {
                        anchors.centerIn: parent
                        text: "󰤨  Wi-Fi"
                        color: qs.wifiOn ? "#192033" : qs.fg
                        font.pixelSize: 15
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            qs.wifiOn = !qs.wifiOn
                            qs.run("nmcli radio wifi " +
                                   (qs.wifiOn ? "on" : "off"))
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    radius: 18
                    color: qs.btOn ? qs.active : qs.surface

                    Text {
                        anchors.centerIn: parent
                        text: "󰂯  Bluetooth"
                        color: qs.btOn ? "#192033" : qs.fg
                        font.pixelSize: 15
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            qs.btOn = !qs.btOn
                            qs.run("bluetoothctl power " +
                                   (qs.btOn ? "on" : "off"))
                        }
                    }
                }
            }

            Text {
                text: "Sound"
                color: qs.muted
                font.pixelSize: 13
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                radius: 24
                color: qs.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    Text {
                        text: qs.mutedAudio ? "󰝟" : "󰕾"
                        color: qs.fg
                        font.pixelSize: 20

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                qs.mutedAudio = !qs.mutedAudio
                                qs.run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
                            }
                        }
                    }

                    SliderBar {
                        Layout.fillWidth: true
                        value: qs.mutedAudio ? 0 : qs.volume
                        onMoved: function(v) {
                            qs.volume = v
                            qs.run("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + v)
                        }
                    }
                }
            }

            Text {
                text: "Brightness"
                color: qs.muted
                font.pixelSize: 13
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                radius: 24
                color: qs.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    Text {
                        text: "󰃠"
                        color: qs.fg
                        font.pixelSize: 20
                    }

                    SliderBar {
                        Layout.fillWidth: true
                        value: qs.brightness
                        onMoved: function(v) {
                            qs.brightness = v
                            qs.run("brightnessctl set " +
                                   Math.max(1, Math.round(v * 100)) + "%")
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#353c4b"
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                PowerButton {
                    symbol: "󰌾"
                    actionCommand: "loginctl lock-session"
                }

                PowerButton {
                    symbol: "󰍃"
                    actionCommand: "hyprctl dispatch exit"
                }

                PowerButton {
                    symbol: "󰜉"
                    actionCommand: "systemctl reboot"
                }

                PowerButton {
                    symbol: "󰐥"
                    actionCommand: "systemctl poweroff"
                }
            }
        }
    }

    component SliderBar: Item {
        id: slider

        property real value: 0
        signal moved(real v)

        implicitHeight: 24

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 8
            radius: 4
            color: "#464e60"

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, slider.value))
                height: parent.height
                radius: 4
                color: qs.active
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor

            function update(x) {
                slider.moved(Math.max(0, Math.min(1, x / width)))
            }

            onPressed: function(mouse) {
                update(mouse.x)
            }

            onPositionChanged: function(mouse) {
                if (pressed) update(mouse.x)
            }
        }
    }

    component PowerButton: Rectangle {
        property string symbol
        property string actionCommand

        Layout.fillWidth: true
        Layout.preferredHeight: 44
        radius: 16
        color: qs.surface

        Text {
            anchors.centerIn: parent
            text: parent.symbol
            color: qs.fg
            font.pixelSize: 21
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                qs.visible = false
                qs.run(parent.actionCommand)
            }
        }
    }
}