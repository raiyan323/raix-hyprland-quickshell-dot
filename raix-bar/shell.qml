//@ pragma IconTheme Raix-Icons

import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower

PanelWindow {
    id: root

    color: "transparent"
    focusable: false

    implicitHeight: barHeight + topMargin + 12

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: root.topMargin
        left: root.sideMargin
        right: root.sideMargin
    }

    exclusiveZone: barHeight + topMargin + 12

    // ================= DEFAULT SETTINGS =================

    property color barColor: "#171b22"
    property real barOpacity: 0.85

    property color fontColor: "#e4e8ef"
    property int fontSize: 14
    property string fontFamily: "JetBrainsMono Nerd Font"

    property int barRadius: 18
    property int barHeight: 36

    property int topMargin: 2
    property int sideMargin: 14

    property color borderColor: "#454d59"
    property int borderWidth: 1

    // ================= LIVE THEME =================

    readonly property color glass: Qt.rgba(
        barColor.r,
        barColor.g,
        barColor.b,
        barOpacity
    )

    readonly property color foreground: fontColor

    readonly property color muted: Qt.rgba(
        fontColor.r,
        fontColor.g,
        fontColor.b,
        0.8
    )

    readonly property color separatorColor: Qt.rgba(
        fontColor.r,
        fontColor.g,
        fontColor.b,
        0.25
    )

    // ================= CONFIG =================

    FileView {
        id: barConfig

        path: Quickshell.env("HOME") +
              "/.config/quickshell/raix-settings/bar.json"

        watchChanges: true

        onFileChanged: reload()

        onLoaded: {
            try {
                const data = JSON.parse(text())

                root.barColor = data.barColor ?? "#171b22"

                root.barOpacity = Math.max(
                    0, Math.min(1, data.barOpacity ?? 0.85)
                )

                root.fontColor = data.fontColor ?? "#e4e8ef"

                root.fontSize = Math.max(
                    8, Math.min(32, data.fontSize ?? 14)
                )

                root.fontFamily =
                    data.fontFamily ?? "JetBrainsMono Nerd Font"

                root.barRadius = Math.max(
                    0, Math.min(50, data.barRadius ?? 18)
                )

                root.barHeight = Math.max(
                    24, Math.min(80, data.barHeight ?? 36)
                )

                root.topMargin = Math.max(
                    0, Math.min(40, data.topMargin ?? 2)
                )

                root.sideMargin = Math.max(
                    0, Math.min(100, data.sideMargin ?? 14)
                )

                root.borderColor = data.borderColor ?? "#454d59"

                root.borderWidth = Math.max(
                    0, Math.min(5, data.borderWidth ?? 1)
                )

            } catch (e) {
                console.warn("Raix Bar: config error:", e)
            }
        }

        onLoadFailed: {
            console.log("Raix Bar: using defaults")
        }
    }

    // ================= SETTINGS PROCESS =================

    Process {
        id: settingsProcess

        command: [
            "qs",
            "-p",
            Quickshell.env("HOME") +
            "/.config/quickshell/raix-settings/shell.qml",
            "--no-duplicate"
        ]
    }

    // ================= FONTS =================

    readonly property string barFont: fontFamily
    readonly property string iconFont: "JetBrainsMono Nerd Font"
    readonly property string logoFont: "JetBrainsMono Nerd Font"

    readonly property int iconSize: 16
    readonly property int logoSize: 23

    // ================= DESIGN =================

    readonly property int padding: 10
    readonly property int itemSpacing: 9
    readonly property int iconSpacing: 4
    readonly property int trayIconSize: 18
    readonly property int blockGap: 12

    // ================= ICONS =================

    property string logoIcon: "󱄅"

    readonly property string clockIcon: "󰔛"
    readonly property string cpuIcon: "󰻠"
    readonly property string ramIcon: "󰍛"
    readonly property string tempIcon: ""
    readonly property string batteryIcon: "󰁹"

    // ================= LIVE VARIABLES =================

    property var now: new Date()

    property string cpuUsage: "--%"
    property string ramUsage: "--%"
    property string cpuTemp: "--°C"

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: root.now = new Date()
    }

    // ================= SYSTEM STATS =================

    Process {
        id: statsProcess

        command: [
            "bash",
            "-c",
            `
            read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

            prevIdle=$((idle + iowait))
            prevTotal=$((user + nice + system + idle + iowait + irq + softirq + steal))

            sleep 1

            read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

            total=$((user + nice + system + idle + iowait + irq + softirq + steal))
            currentIdle=$((idle + iowait))

            diff=$((total - prevTotal))
            idleDiff=$((currentIdle - prevIdle))

            if [ "$diff" -gt 0 ]; then
                cpuUsage=$((100 * (diff - idleDiff) / diff))
            else
                cpuUsage=0
            fi

            ramUsage=$(awk '
                /MemTotal:/ {total=$2}
                /MemAvailable:/ {available=$2}
                END {
                    if (total > 0)
                        printf "%d", (total-available)*100/total
                    else
                        printf "0"
                }
            ' /proc/meminfo)

            temp="--"

            for file in /sys/class/hwmon/hwmon*/temp1_input; do
                if [ -r "$file" ]; then
                    read -r name < "$(dirname "$file")/name"

                    if [ "$name" = "coretemp" ] || [ "$name" = "k10temp" ]; then
                        read -r rawTemp < "$file"
                        temp=$((rawTemp / 1000))
                        break
                    fi
                fi
            done

            echo "$cpuUsage $ramUsage $temp"
            `
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/)

                if (parts.length === 3) {
                    root.cpuUsage = parts[0] + "%"
                    root.ramUsage = parts[1] + "%"

                    root.cpuTemp = parts[2] === "--"
                        ? "--°C"
                        : parts[2] + "°C"
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            if (!statsProcess.running)
                statsProcess.running = true
        }
    }

    // ================= LEFT BLOCK =================

    Rectangle {
        id: leftBlock

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter

        width: Math.min(
            leftRow.implicitWidth + root.padding * 2,
            Math.max(0, centerBlock.x - root.blockGap)
        )

        height: root.barHeight
        radius: root.barRadius
        color: root.glass

        border.width: root.borderWidth
        border.color: root.borderColor

        antialiasing: true
        clip: true

        RowLayout {
            id: leftRow

            anchors.left: parent.left
            anchors.leftMargin: root.padding
            anchors.verticalCenter: parent.verticalCenter

            spacing: root.itemSpacing

            Text {
                text: root.logoIcon
                color: root.foreground

                font.family: root.logoFont
                font.pixelSize: root.logoSize
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 16
                color: root.separatorColor
            }

            // ================= WORKSPACES =================

            Row {
                spacing: 5

                Repeater {
                    model: Hyprland.workspaces

                    delegate: Item {
                        id: workspaceItem

                        required property var modelData

                        width: modelData.active ? 26 : 12
                        height: 24

                        Behavior on width {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }

                        Rectangle {
                            anchors.centerIn: parent

                            width: workspaceItem.modelData.active ? 22 : 7
                            height: workspaceItem.modelData.active ? 9 : 7

                            radius: 10
                            color: root.foreground

                            opacity: workspaceItem.modelData.active ? 1 : 0.45

                            Behavior on width {
                                NumberAnimation {
                                    duration: 180
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: workspaceItem.modelData.activate()
                        }
                    }
                }
            }

            Rectangle {
                visible: runningApps.implicitWidth > 0

                Layout.preferredWidth: 1
                Layout.preferredHeight: 16

                color: root.separatorColor
            }

            RunningApps {
                id: runningApps

                Layout.preferredWidth: implicitWidth
                Layout.preferredHeight: 30

                foreground: root.foreground

                iconSize: 22
                itemWidth: 34
                itemHeight: 30
            }
        }
    }

    // ================= CENTER BLOCK =================

    Rectangle {
        id: centerBlock

        anchors.verticalCenter: parent.verticalCenter

        width: centerRow.implicitWidth + root.padding * 2
        height: root.barHeight

        x: Math.max(
            0,
            Math.min(
                (root.width - width) / 2,
                rightBlock.x - width - root.blockGap
            )
        )

        color: root.glass
        radius: root.barRadius

        border.width: root.borderWidth
        border.color: root.borderColor

        antialiasing: true

        RowLayout {
            id: centerRow

            anchors.centerIn: parent
            spacing: root.itemSpacing

            Text {
                text: root.clockIcon
                color: root.foreground

                font.family: root.iconFont
                font.pixelSize: root.iconSize
            }

            Text {
                text: Qt.formatDateTime(root.now, "hh:mm")
                color: root.foreground

                font.family: root.barFont
                font.pixelSize: root.fontSize
                font.weight: Font.DemiBold
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 16
                color: root.separatorColor
            }

            Text {
                text: Qt.formatDateTime(root.now, "ddd, dd MMM")
                color: root.muted

                font.family: root.barFont
                font.pixelSize: root.fontSize
            }
        }

        MouseArea {
            anchors.fill: parent
            z: 10

            cursorShape: Qt.PointingHandCursor

            onClicked: {
                calendarPopup.visible = !calendarPopup.visible
            }
        }
    }

    // ================= RIGHT BLOCK =================

    Rectangle {
        id: rightBlock

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        width: rightRow.implicitWidth + root.padding * 2
        height: root.barHeight

        radius: root.barRadius
        color: root.glass

        border.width: root.borderWidth
        border.color: root.borderColor

        antialiasing: true

        RowLayout {
            id: rightRow

            anchors.centerIn: parent
            spacing: root.itemSpacing

            // ================= CPU =================

            RowLayout {
                spacing: root.iconSpacing

                Text {
                    text: root.cpuIcon
                    color: root.foreground

                    font.family: root.iconFont
                    font.pixelSize: root.iconSize
                }

                Text {
                    text: root.cpuUsage
                    color: root.foreground

                    font.family: root.barFont
                    font.pixelSize: root.fontSize
                }
            }

            // ================= RAM =================

            RowLayout {
                spacing: root.iconSpacing

                Text {
                    text: root.ramIcon
                    color: root.foreground

                    font.family: root.iconFont
                    font.pixelSize: root.iconSize
                }

                Text {
                    text: root.ramUsage
                    color: root.foreground

                    font.family: root.barFont
                    font.pixelSize: root.fontSize
                }
            }

            // ================= TEMPERATURE =================

            RowLayout {
                spacing: root.iconSpacing

                Text {
                    text: root.tempIcon
                    color: root.foreground

                    font.family: root.iconFont
                    font.pixelSize: root.iconSize
                }

                Text {
                    text: root.cpuTemp
                    color: root.foreground

                    font.family: root.barFont
                    font.pixelSize: root.fontSize
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 16
                color: root.separatorColor
            }

            // ================= VOLUME =================

            Volume {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 28
            }

            // ================= WIFI =================

            Wifi {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 28
            }

            // ================= SYSTEM TRAY =================

            RowLayout {
                spacing: 6

                Repeater {
                    model: SystemTray.items

                    delegate: Item {
                        id: trayItem

                        required property var modelData

                        Layout.preferredWidth: root.trayIconSize
                        Layout.preferredHeight: root.trayIconSize

                        Image {
                            anchors.fill: parent
                            source: trayItem.modelData.icon

                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: trayItem.modelData.activate()
                        }
                    }
                }
            }

            // ================= BATTERY =================

            RowLayout {
                visible: UPower.displayDevice.isLaptopBattery
                spacing: root.iconSpacing

                Text {
                    text: root.batteryIcon
                    color: root.foreground

                    font.family: root.iconFont
                    font.pixelSize: root.iconSize
                }

                Text {
                    text: Math.round(
                        UPower.displayDevice.percentage * 100
                    ) + "%"

                    color: root.foreground

                    font.family: root.barFont
                    font.pixelSize: root.fontSize
                }
            }

            // ================= POWER =================

            Power {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 28
            }

            // ================= CLIPBOARD =================

            Item {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 28

                Text {
                    anchors.centerIn: parent

                    text: "󰅍"
                    color: root.foreground

                    font.family: root.iconFont
                    font.pixelSize: root.iconSize
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: clipboardProcess.running = true
                }
            }

            // ================= QUICK SETTINGS =================

            Item {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 28

                Text {
                    anchors.centerIn: parent

                    text: "󰒓"
                    color: root.foreground

                    font.family: root.iconFont
                    font.pixelSize: root.iconSize
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        quickSettings.visible = !quickSettings.visible
                    }
                }
            }

            // ================= RAIX SETTINGS =================

            Item {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 28

                Text {
                    anchors.centerIn: parent

                    text: "󰏖"
                    color: root.foreground

                    font.family: root.iconFont
                    font.pixelSize: root.iconSize
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        if (!settingsProcess.running)
                            settingsProcess.running = true
                    }
                }
            }
        }
    }

    // ================= CLIPBOARD PROCESS =================

    Process {
        id: clipboardProcess

        command: [
            "qs",
            "-p",
            Quickshell.env("HOME") +
            "/.config/quickshell/raix-clipboard/shell.qml",
            "ipc",
            "call",
            "clipboard",
            "toggle"
        ]
    }

    // ================= POPUPS =================

    Calendar {
        id: calendarPopup
        bar: root
    }

    QuickSettings {
        id: quickSettings
        bar: root
    }
}