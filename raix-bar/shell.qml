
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
    implicitHeight: 50
    focusable: false

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: 7
        left: 14
        right: 14
    }

    exclusiveZone: 50

    // ========================================
    // THEME
    // ========================================

    readonly property color glass: Qt.rgba(1, 1, 1, 0.08)
    readonly property color foreground: "#FFFFFF"
    readonly property color muted: "#CCCCCC"
    readonly property color separatorColor: "#40FFFFFF"

    // ========================================
    // FONTS
    // ========================================

    readonly property string barFont: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "JetBrainsMono Nerd Font"
    readonly property string logoFont: "JetBrainsMono Nerd Font"

    readonly property int fontSize: 14
    readonly property int iconSize: 16
    readonly property int logoSize: 23

    // ========================================
    // DESIGN
    // ========================================

    readonly property int barHeight: 36
    readonly property int padding: 10
    readonly property int itemSpacing: 9
    readonly property int iconSpacing: 4
    readonly property int trayIconSize: 18

    // ========================================
    // ICONS
    // ========================================

    property string logoIcon: "󱄅"

    readonly property string clockIcon: "󰔛"
    readonly property string cpuIcon: "󰻠"
    readonly property string ramIcon: "󰍛"
    readonly property string tempIcon: ""
    readonly property string batteryIcon: "󰁹"

    // ========================================
    // LIVE VARIABLES
    // ========================================

    property var now: new Date()

    property string cpuUsage: "--%"
    property string ramUsage: "--%"
    property string cpuTemp: "--°C"

    // ========================================
    // CLOCK
    // ========================================

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: root.now = new Date()
    }

    // ========================================
    // SYSTEM STATS
    // ========================================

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
                    read -r name < "\${file%/*}/name"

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

    // ========================================
    // LEFT BLOCK
    // LOGO + WORKSPACES + APP
    // ========================================

    Rectangle {
        id: leftBlock

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter

        width: leftRow.implicitWidth + root.padding * 2
        height: root.barHeight
        radius: height / 2

        color: root.glass
        border.width: 0
        antialiasing: true

        RowLayout {
            id: leftRow

            anchors.centerIn: parent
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

            Row {
                spacing: 5

                Repeater {
                    model: Hyprland.workspaces

                    delegate: Item {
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

                            width: modelData.active ? 22 : 7
                            height: modelData.active ? 9 : 7
                            radius: 10

                            color: modelData.active
                                ? root.foreground
                                : "#777777"

                            opacity: modelData.active ? 1 : 0.6

                            Behavior on width {
                                NumberAnimation {
                                    duration: 180
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: modelData.activate()
                        }
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 16
                color: root.separatorColor
                visible: Hyprland.activeToplevel !== null
            }

            Text {
                visible: Hyprland.activeToplevel !== null

                text: Hyprland.activeToplevel
                    ? Hyprland.activeToplevel.title
                    : ""

                color: root.foreground
                font.family: root.barFont
                font.pixelSize: root.fontSize
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }

    // ========================================
    // CENTER BLOCK
    // CLOCK + DATE
    // ========================================

    Rectangle {
        id: centerBlock

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        width: centerRow.implicitWidth + root.padding * 2
        height: root.barHeight
        radius: height / 2

        color: root.glass
        border.width: 0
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
                width: 1
                height: 16
                color: root.separatorColor
            }

            Text {
                text: Qt.formatDateTime(root.now, "ddd, dd MMM")
                color: root.muted
                font.family: root.barFont
                font.pixelSize: root.fontSize
            }
        }

        // CLOCK CLICK AREA

        MouseArea {
            anchors.fill: parent
            z: 10
            cursorShape: Qt.PointingHandCursor

            onClicked: {
                calendarPopup.visible = !calendarPopup.visible
            }
        }
    }

    // ========================================
    // RIGHT BLOCK
    // SYSTEM STATUS
    // ========================================

    Rectangle {
        id: rightBlock

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        width: rightRow.implicitWidth + root.padding * 2
        height: root.barHeight
        radius: height / 2

        color: root.glass
        border.width: 0
        antialiasing: true

        RowLayout {
            id: rightRow

            anchors.centerIn: parent
            spacing: root.itemSpacing

            // CPU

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

            // RAM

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

            // TEMPERATURE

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

            // VOLUME

            Volume {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 28
            }

            // WIFI

            Wifi {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 28
            }

            // SYSTEM TRAY

            RowLayout {
                spacing: 6

                Repeater {
                    model: SystemTray.items

                    delegate: Item {
                        required property var modelData

                        Layout.preferredWidth: root.trayIconSize
                        Layout.preferredHeight: root.trayIconSize

                        Image {
                            anchors.fill: parent
                            source: modelData.icon
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.activate()
                        }
                    }
                }
            }

            // BATTERY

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

            // POWER

            Power {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 28
            }

            // QUICK SETTINGS BUTTON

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
                        quickSettings.visible =
                            !quickSettings.visible
                    }
                }
            }
        }
    }

    // ========================================
    // SEPARATE POPUP COMPONENTS
    // ========================================

    Calendar {
        id: calendarPopup
        bar: root
    }

    QuickSettings {
        id: quickSettings
        bar: root
    }
}
