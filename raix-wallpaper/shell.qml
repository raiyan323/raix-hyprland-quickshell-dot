
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    // ================= CONFIG =================

    property string wallpaperDir: Quickshell.env("HOME") + "/Pictures/wallpapers"

    property var wallpapers: []
    property var monitors: []

    property string selectedWallpaper: ""
    property string currentWallpaper: ""
    property string statusMessage: "Choose a wallpaper"

    property int monitorIndex: 0
    property bool applying: false

    readonly property color bg: "#ed111722"
    readonly property color surface: "#202838"
    readonly property color card: "#263244"
    readonly property color hover: "#34445a"
    readonly property color accent: "#b7a5ed"
    readonly property color muted: "#929daf"
    readonly property color textColor: "#edf0f7"

    // ================= FUNCTIONS =================

    function scanWallpapers() {
        statusMessage = "Scanning wallpapers..."
        scanProcess.running = true
    }

    function selectWallpaper(path) {
        selectedWallpaper = path
        statusMessage = "Wallpaper selected"
    }

    function addWallpaper(path) {
        if (!path || path.length === 0)
            return

        if (!wallpapers.includes(path))
            wallpapers = [...wallpapers, path]

        selectWallpaper(path)
    }

    function applyWallpaper() {
        if (selectedWallpaper === "") {
            statusMessage = "Select a wallpaper first"
            return
        }

        if (applying)
            return

        applying = true
        monitors = []
        monitorIndex = 0

        statusMessage = "Detecting monitors..."
        monitorProcess.running = true
    }

    function applyNextMonitor() {
        if (monitorIndex >= monitors.length) {
            applying = false
            currentWallpaper = selectedWallpaper
            statusMessage = "Wallpaper applied successfully"
            return
        }

        statusMessage = "Applying to " + monitors[monitorIndex]

        applyProcess.command = [
            "hyprctl",
            "hyprpaper",
            "wallpaper",
            monitors[monitorIndex] + "," + selectedWallpaper + ",cover"
        ]

        applyProcess.running = true
    }

    function closeSelector() {
        wallpaperWindow.visible = false
    }

    // ================= SCAN WALLPAPERS =================

    Process {
        id: scanProcess

        command: [
            "find",
            root.wallpaperDir,
            "-maxdepth", "2",
            "-type", "f",
            "(",
            "-iname", "*.jpg",
            "-o", "-iname", "*.jpeg",
            "-o", "-iname", "*.png",
            "-o", "-iname", "*.webp",
            "-o", "-iname", "*.bmp",
            "-o", "-iname", "*.avif",
            ")"
        ]

        stdout: StdioCollector {
            id: scanOutput

            onStreamFinished: {
                var result = scanOutput.text.trim()

                if (result.length === 0) {
                    root.wallpapers = []
                    root.statusMessage = "No wallpapers found"
                    return
                }

                var paths = result.split("\n")

                paths.sort(function(a, b) {
                    return a.toLowerCase().localeCompare(b.toLowerCase())
                })

                root.wallpapers = paths

                if (root.selectedWallpaper === "" && paths.length > 0)
                    root.selectedWallpaper = paths[0]

                root.statusMessage = paths.length + " wallpapers found"
            }
        }

        onExited: function(exitCode) {
            if (exitCode !== 0)
                root.statusMessage = "Could not scan wallpaper folder"
        }
    }

    // ================= MONITOR DETECTION =================

    Process {
        id: monitorProcess

        command: ["hyprctl", "-j", "monitors"]

        stdout: StdioCollector {
            id: monitorOutput

            onStreamFinished: {
                try {
                    var data = JSON.parse(monitorOutput.text)

                    root.monitors = []

                    for (var i = 0; i < data.length; i++)
                        root.monitors.push(data[i].name)

                    if (root.monitors.length === 0) {
                        root.applying = false
                        root.statusMessage = "No monitors detected"
                        return
                    }

                    root.monitorIndex = 0
                    root.applyNextMonitor()

                } catch (error) {
                    root.applying = false
                    root.statusMessage = "Monitor detection failed"
                }
            }
        }

        onExited: function(exitCode) {
            if (exitCode !== 0) {
                root.applying = false
                root.statusMessage = "Hyprland monitor query failed"
            }
        }
    }

    // ================= APPLY WALLPAPER =================

    Process {
        id: applyProcess

        stdout: StdioCollector {
            id: applyOutput
        }

        stderr: StdioCollector {
            id: applyError
        }

        onExited: function(exitCode) {
            if (exitCode === 0) {
                root.monitorIndex++
                root.applyNextMonitor()
            } else {
                root.applying = false
                root.statusMessage = "Apply failed: " + applyError.text
            }
        }
    }

    // ================= FILE DIALOG =================

    FileDialog {
        id: fileDialog

        title: "Choose Wallpaper"
        fileMode: FileDialog.OpenFile

        nameFilters: [
            "Images (*.png *.jpg *.jpeg *.webp *.bmp *.avif)"
        ]

        onAccepted: {
            root.addWallpaper(selectedFile.toLocalFile())
        }
    }

    // ==================================================
    // WINDOW - SAME STRUCTURE AS RAIX LAUNCHER
    // ==================================================

    PanelWindow {
        id: wallpaperWindow

        visible: true

        implicitWidth: 900
        implicitHeight: 650

        anchors {
            bottom: true
        }

        margins.bottom: 55

        color: "transparent"

        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // ================= KEYBOARD =================

        Item {
            anchors.fill: parent
            focus: true

            Keys.onEscapePressed: {
                root.closeSelector()
            }
        }

        // ================= MAIN PANEL =================

        Rectangle {
            id: mainPanel

            anchors.fill: parent

            radius: 22
            color: root.bg

            border.width: 1
            border.color: "#354158"

            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22

                spacing: 16

                // ================= HEADER =================

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        width: 42
                        height: 42
                        radius: 14
                        color: "#302c45"

                        Text {
                            anchors.centerIn: parent
                            text: "◈"
                            color: root.accent
                            font.pixelSize: 25
                        }
                    }

                    ColumnLayout {
                        spacing: 2

                        Text {
                            text: "Wallpaper Studio"
                            color: root.textColor
                            font.pixelSize: 21
                            font.weight: Font.DemiBold
                        }

                        Text {
                            text: "Choose your desktop background"
                            color: root.muted
                            font.pixelSize: 12
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 12
                        color: closeMouse.containsMouse ? "#503c50" : root.card

                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            color: root.textColor
                            font.pixelSize: 23
                        }

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.closeSelector()
                        }
                    }
                }

                // ================= PREVIEW =================

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 185

                    radius: 16
                    color: root.surface
                    clip: true

                    Image {
                        anchors.fill: parent

                        source: root.selectedWallpaper !== ""
                                ? "file://" + root.selectedWallpaper
                                : ""

                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: false
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom

                        height: 65

                        gradient: Gradient {
                            GradientStop {
                                position: 0.0
                                color: "transparent"
                            }

                            GradientStop {
                                position: 1.0
                                color: "#dd090d16"
                            }
                        }
                    }

                    ColumnLayout {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom

                        anchors.leftMargin: 17
                        anchors.bottomMargin: 13

                        spacing: 3

                        Text {
                            text: "SELECTED WALLPAPER"
                            color: "#c9c1e9"
                            font.pixelSize: 9
                            font.weight: Font.Bold
                        }

                        Text {
                            Layout.maximumWidth: 700

                            text: root.selectedWallpaper !== ""
                                  ? root.selectedWallpaper.split("/").pop()
                                  : "No wallpaper selected"

                            color: "white"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            elide: Text.ElideMiddle
                        }
                    }
                }

                // ================= LIBRARY HEADER =================

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "Your Wallpapers"
                        color: root.textColor
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                    }

                    Rectangle {
                        radius: 8
                        color: "#30364b"

                        implicitWidth: countText.implicitWidth + 14
                        implicitHeight: 23

                        Text {
                            id: countText
                            anchors.centerIn: parent

                            text: root.wallpapers.length + " images"
                            color: root.muted
                            font.pixelSize: 10
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        width: 75
                        height: 30
                        radius: 9

                        color: refreshMouse.containsMouse
                               ? root.hover
                               : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "↻  Refresh"
                            color: root.muted
                            font.pixelSize: 11
                        }

                        MouseArea {
                            id: refreshMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.scanWallpapers()
                        }
                    }
                }

                // ================= WALLPAPER GRID =================

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    radius: 15
                    color: "#801a2230"
                    clip: true

                    GridView {
                        id: wallpaperGrid

                        anchors.fill: parent
                        anchors.margins: 12

                        cellWidth: 170
                        cellHeight: 112

                        model: root.wallpapers
                        clip: true

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                        }

                        delegate: Rectangle {
                            id: wallpaperCard

                            required property string modelData

                            width: 158
                            height: 98

                            radius: 12

                            color: root.selectedWallpaper === modelData
                                   ? "#554b65"
                                   : root.card

                            border.width: root.selectedWallpaper === modelData ? 2 : 1

                            border.color: root.selectedWallpaper === modelData
                                          ? root.accent
                                          : "#354158"

                            clip: true

                            Image {
                                anchors.fill: parent

                                source: "file://" + wallpaperCard.modelData
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: false
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom

                                height: 28
                                color: "#bb101722"

                                Text {
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8

                                    verticalAlignment: Text.AlignVCenter

                                    text: wallpaperCard.modelData.split("/").pop()

                                    color: root.textColor
                                    font.pixelSize: 9
                                    elide: Text.ElideMiddle
                                }
                            }

                            Rectangle {
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 7

                                width: 19
                                height: 19
                                radius: 10

                                color: root.accent
                                visible: root.selectedWallpaper === modelData

                                Text {
                                    anchors.centerIn: parent
                                    text: "✓"
                                    color: "#191724"
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true

                                onClicked: {
                                    root.selectWallpaper(wallpaperCard.modelData)
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent

                            visible: root.wallpapers.length === 0

                            text: "No wallpapers found\nUse Browse to add images"

                            color: root.muted
                            font.pixelSize: 13
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }

                // ================= FOOTER =================

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42

                        radius: 12
                        color: "#202b3b"

                        Text {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12

                            verticalAlignment: Text.AlignVCenter

                            text: root.statusMessage
                            color: root.muted
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 95
                        Layout.preferredHeight: 42

                        radius: 12

                        color: browseMouse.containsMouse
                               ? root.hover
                               : "#303a4c"

                        Text {
                            anchors.centerIn: parent
                            text: "Browse"
                            color: root.textColor
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: browseMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: fileDialog.open()
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 135
                        Layout.preferredHeight: 42

                        radius: 12

                        color: root.applying
                               ? "#514a62"
                               : applyMouse.containsMouse
                                 ? "#c9b9f5"
                                 : root.accent

                        Text {
                            anchors.centerIn: parent

                            text: root.applying
                                  ? "Applying..."
                                  : "Apply Wallpaper"

                            color: "#191724"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }

                        MouseArea {
                            id: applyMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: !root.applying
                            onClicked: root.applyWallpaper()
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        scanWallpapers()
    }
}
