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

    property string wallpaperDir:
        Quickshell.env("HOME") + "/Pictures/wallpapers"

    property var wallpapers: []

    property string selectedWallpaper: ""
    property string currentWallpaper: ""
    property string applyingWallpaper: ""

    property string statusMessage: "Loading wallpapers..."

    property bool applying: false
    property bool scanning: false
    property bool querying: false

    readonly property color bg: "#f0151924"
    readonly property color surface: "#202633"
    readonly property color card: "#262e3d"
    readonly property color hover: "#343d50"

    readonly property color accent: "#b9a5f5"
    readonly property color accentDark: "#44395e"

    readonly property color muted: "#929caf"
    readonly property color textColor: "#edf0f7"
    readonly property color borderColor: "#354052"

    readonly property color success: "#8cdbb3"

    readonly property string uiFont: "Inter"
    readonly property string iconFont: "JetBrainsMono Nerd Font"

    // ================= HELPERS =================

    function fileName(path) {
        if (!path || path === "")
            return "No wallpaper selected"

        return path.split("/").pop()
    }

    function imageUrl(path) {
        if (!path || path === "")
            return ""

        return "file://" + path.split("/")
            .map(function(part) {
                return encodeURIComponent(part)
            })
            .join("/")
    }

    function syncSelection() {
        if (scanning || querying)
            return

        if (currentWallpaper !== "" &&
            wallpapers.includes(currentWallpaper)) {

            selectedWallpaper = currentWallpaper

            statusMessage = "Current wallpaper selected"

            wallpaperGrid.positionViewAtIndex(
                wallpapers.indexOf(currentWallpaper),
                GridView.Contain
            )

        } else if (wallpapers.length > 0) {

            if (!wallpapers.includes(selectedWallpaper))
                selectedWallpaper = wallpapers[0]

            statusMessage = wallpapers.length +
                " wallpapers found"

        } else {

            selectedWallpaper = ""
            statusMessage = "No wallpapers found"
        }
    }

    function selectWallpaper(path) {
        if (applying)
            return

        selectedWallpaper = path

        if (path === currentWallpaper)
            statusMessage = "Currently active wallpaper"
        else
            statusMessage = "Wallpaper selected"
    }

    function addWallpaper(path) {
        if (!path || path === "")
            return

        if (!wallpapers.includes(path)) {
            var updated = wallpapers.slice()

            updated.unshift(path)

            wallpapers = updated
        }

        selectWallpaper(path)
    }

    // ================= REFRESH =================

    function refreshWallpapers() {
        if (scanning || querying || applying)
            return

        statusMessage = "Refreshing library..."

        scanning = true
        querying = true

        scanProcess.running = true
        queryProcess.running = true
    }

    // ================= APPLY =================

    function applyWallpaper() {
        if (selectedWallpaper === "" || applying)
            return

        if (selectedWallpaper === currentWallpaper) {
            statusMessage = "Wallpaper is already active"
            return
        }

        applying = true
        applyingWallpaper = selectedWallpaper

        statusMessage = "Applying wallpaper..."

        applyProcess.command = [
            "awww",
            "img",
            applyingWallpaper,
            "--transition-type", "grow",
            "--transition-duration", "1.5",
            "--transition-fps", "60"
        ]

        applyProcess.running = true
    }

    function closeSelector() {
        Qt.quit()
    }

    // ================= QUERY CURRENT WALLPAPER =================

    Process {
        id: queryProcess

        command: ["awww", "query"]

        stdout: StdioCollector {
            id: queryOutput

            onStreamFinished: {
                var output = queryOutput.text.trim()

                var lines = output.split("\n")

                var found = ""

                for (var i = 0; i < lines.length; i++) {

                    var match = lines[i].match(
                        /currently displaying:\s*image:\s*(.*)/
                    )

                    if (match && match[1]) {
                        found = match[1].trim()
                        break
                    }
                }

                root.currentWallpaper = found
            }
        }

        stderr: StdioCollector {
            id: queryError
        }

        onExited: function(exitCode) {
            root.querying = false

            if (exitCode !== 0) {
                root.currentWallpaper = ""
                root.statusMessage = "Awww daemon not connected"
            }

            root.syncSelection()
        }
    }

    // ================= SCAN LIBRARY =================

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
            ")",
            "-print0"
        ]

        stdout: StdioCollector {
            id: scanOutput

            onStreamFinished: {
                var result = scanOutput.text

                var paths = result.split("\0")
                    .filter(function(path) {
                        return path.length > 0
                    })

                paths.sort(function(a, b) {
                    return a.toLowerCase()
                        .localeCompare(b.toLowerCase())
                })

                root.wallpapers = paths
            }
        }

        onExited: function(exitCode) {
            root.scanning = false

            if (exitCode !== 0) {
                root.statusMessage =
                    "Could not scan wallpaper folder"
            }

            root.syncSelection()
        }
    }

    // ================= APPLY PROCESS =================

    Process {
        id: applyProcess

        stderr: StdioCollector {
            id: applyError
        }

        onExited: function(exitCode) {
            root.applying = false

            if (exitCode === 0) {

                root.currentWallpaper =
                    root.applyingWallpaper

                root.selectedWallpaper =
                    root.applyingWallpaper

                root.statusMessage =
                    "Wallpaper applied successfully"

                closeTimer.start()

            } else {

                root.statusMessage =
                    "Apply failed: " + applyError.text.trim()
            }
        }
    }

    Timer {
        id: closeTimer

        interval: 450
        repeat: false

        onTriggered: root.closeSelector()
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
            root.addWallpaper(
                selectedFile.toLocalFile()
            )
        }
    }

    // ================= MAIN WINDOW =================

    PanelWindow {
        id: wallpaperWindow

        visible: true

        implicitWidth: 960
        implicitHeight: 660

        anchors {
            bottom: true
        }

        margins.bottom: 60

        color: "transparent"

        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay

        WlrLayershell.keyboardFocus:
            WlrKeyboardFocus.Exclusive

        Item {
            anchors.fill: parent

            focus: true

            Keys.onEscapePressed:
                root.closeSelector()
        }

        // ================= MAIN BACKGROUND =================

        Rectangle {
            id: mainPanel

            anchors.fill: parent

            radius: 24
            color: root.bg

            border.width: 1
            border.color: root.borderColor

            clip: true

            // Top accent line

            Rectangle {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter

                width: 180
                height: 2
                radius: 2

                gradient: Gradient {
                    orientation: Gradient.Horizontal

                    GradientStop {
                        position: 0
                        color: "transparent"
                    }

                    GradientStop {
                        position: 0.5
                        color: root.accent
                    }

                    GradientStop {
                        position: 1
                        color: "transparent"
                    }
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22

                spacing: 16

                // ================= HEADER =================

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 48

                        radius: 15
                        color: root.accentDark

                        border.color: "#62547e"

                        Text {
                            anchors.centerIn: parent

                            text: "󰸉"

                            font.family: root.iconFont
                            font.pixelSize: 26

                            color: root.accent
                        }
                    }

                    ColumnLayout {
                        spacing: 2

                        Text {
                            text: "Wallpaper Studio"

                            font.family: root.uiFont
                            font.pixelSize: 23
                            font.weight: Font.DemiBold

                            color: root.textColor
                        }

                        Text {
                            text: "Raix Desktop • Awww"

                            font.family: root.uiFont
                            font.pixelSize: 12

                            color: root.muted
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // Connected status

                    Rectangle {
                        Layout.preferredWidth: 92
                        Layout.preferredHeight: 28

                        radius: 10
                        color: "#263b35"

                        visible: root.currentWallpaper !== ""

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 6

                            Rectangle {
                                width: 7
                                height: 7
                                radius: 4

                                color: root.success
                            }

                            Text {
                                text: "Active"

                                font.family: root.uiFont
                                font.pixelSize: 11

                                color: root.success
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36

                        radius: 12

                        color: closeMouse.containsMouse
                            ? "#533642"
                            : root.card

                        Text {
                            anchors.centerIn: parent

                            text: "×"
                            font.pixelSize: 25

                            color: root.textColor
                        }

                        MouseArea {
                            id: closeMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.closeSelector()
                        }
                    }
                }

                // ================= PREVIEW =================

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 200

                    radius: 17
                    color: root.surface

                    border.width: 1
                    border.color: root.borderColor

                    clip: true

                    Image {
                        anchors.fill: parent

                        source: root.imageUrl(
                            root.selectedWallpaper
                        )

                        fillMode: Image.PreserveAspectCrop

                        asynchronous: true
                        cache: true

                        sourceSize.width: 1600
                    }

                    // Bottom gradient

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom

                        height: 85

                        gradient: Gradient {
                            GradientStop {
                                position: 0
                                color: "transparent"
                            }

                            GradientStop {
                                position: 1
                                color: "#ee10131c"
                            }
                        }
                    }

                    // Preview label

                    Column {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom

                        anchors.margins: 16

                        spacing: 4

                        Text {
                            text: root.selectedWallpaper !== "" &&
                                  root.selectedWallpaper ===
                                  root.currentWallpaper
                                ? "CURRENT WALLPAPER"
                                : "WALLPAPER PREVIEW"

                            font.family: root.uiFont
                            font.pixelSize: 10
                            font.weight: Font.Bold

                            color: root.accent
                        }

                        Text {
                            width: 650

                            text: root.fileName(
                                root.selectedWallpaper
                            )

                            font.family: root.uiFont
                            font.pixelSize: 16
                            font.weight: Font.DemiBold

                            color: "white"

                            elide: Text.ElideMiddle
                        }
                    }

                    // Current badge

                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right

                        anchors.margins: 12

                        width: 82
                        height: 26

                        radius: 9
                        color: "#dd263b35"

                        visible: root.selectedWallpaper !== "" &&
                                 root.selectedWallpaper ===
                                 root.currentWallpaper

                        Text {
                            anchors.centerIn: parent

                            text: "✓ Current"

                            color: root.success

                            font.family: root.uiFont
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }
                    }
                }

                // ================= LIBRARY HEADER =================

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    Text {
                        text: "Wallpaper Library"

                        font.family: root.uiFont
                        font.pixelSize: 17
                        font.weight: Font.DemiBold

                        color: root.textColor
                    }

                    Rectangle {
                        Layout.preferredWidth: countText.implicitWidth + 18
                        Layout.preferredHeight: 24

                        radius: 8
                        color: root.card

                        Text {
                            id: countText

                            anchors.centerIn: parent

                            text: root.wallpapers.length + " images"

                            font.family: root.uiFont
                            font.pixelSize: 11

                            color: root.muted
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.preferredWidth: 92
                        Layout.preferredHeight: 32

                        radius: 10

                        color: refreshMouse.containsMouse
                            ? root.hover
                            : root.card

                        Text {
                            anchors.centerIn: parent

                            text: "↻ Refresh"

                            font.family: root.uiFont
                            font.pixelSize: 12

                            color: root.textColor
                        }

                        MouseArea {
                            id: refreshMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.refreshWallpapers()
                        }
                    }
                }

                // ================= WALLPAPER GRID =================

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    radius: 16
                    color: "#80171d28"

                    border.width: 1
                    border.color: "#293344"

                    clip: true

                    GridView {
                        id: wallpaperGrid

                        anchors.fill: parent
                        anchors.margins: 10

                        cellWidth: width / 5
                        cellHeight: 112

                        model: root.wallpapers

                        clip: true

                        boundsBehavior: Flickable.StopAtBounds

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                        }

                        delegate: Item {
                            id: delegateItem

                            required property string modelData
                            required property int index

                            width: wallpaperGrid.cellWidth
                            height: wallpaperGrid.cellHeight

                            readonly property bool selected:
                                root.selectedWallpaper === modelData

                            readonly property bool current:
                                root.currentWallpaper === modelData

                            Rectangle {
                                id: wallpaperCard

                                anchors.fill: parent
                                anchors.margins: 5

                                radius: 12

                                color: root.card

                                border.width: delegateItem.selected
                                    ? 2 : 1

                                border.color: delegateItem.selected
                                    ? root.accent
                                    : cardMouse.containsMouse
                                      ? "#69758a"
                                      : root.borderColor

                                clip: true

                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 2

                                    source: root.imageUrl(
                                        delegateItem.modelData
                                    )

                                    fillMode: Image.PreserveAspectCrop

                                    asynchronous: true
                                    cache: true

                                    sourceSize.width: 320
                                    sourceSize.height: 200
                                }

                                // Filename background

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom

                                    height: 28

                                    color: "#dd151a25"

                                    Text {
                                        anchors.fill: parent

                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 8

                                        verticalAlignment:
                                            Text.AlignVCenter

                                        text: root.fileName(
                                            delegateItem.modelData
                                        )

                                        font.family: root.uiFont
                                        font.pixelSize: 10

                                        color: root.textColor

                                        elide: Text.ElideMiddle
                                    }
                                }

                                // Current wallpaper badge

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.top: parent.top

                                    anchors.margins: 6

                                    width: 52
                                    height: 19

                                    radius: 6
                                    color: "#e0254034"

                                    visible: delegateItem.current

                                    Text {
                                        anchors.centerIn: parent

                                        text: "CURRENT"

                                        font.family: root.uiFont
                                        font.pixelSize: 8
                                        font.weight: Font.Bold

                                        color: root.success
                                    }
                                }

                                // Selected indicator

                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.top: parent.top

                                    anchors.margins: 6

                                    width: 21
                                    height: 21

                                    radius: 11
                                    color: root.accent

                                    visible: delegateItem.selected

                                    Text {
                                        anchors.centerIn: parent

                                        text: "✓"

                                        font.pixelSize: 13
                                        font.weight: Font.Bold

                                        color: "#211a31"
                                    }
                                }

                                MouseArea {
                                    id: cardMouse

                                    anchors.fill: parent

                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor

                                    onClicked: {
                                        root.selectWallpaper(
                                            delegateItem.modelData
                                        )
                                    }

                                    onDoubleClicked: {
                                        root.selectWallpaper(
                                            delegateItem.modelData
                                        )

                                        root.applyWallpaper()
                                    }
                                }
                            }
                        }
                    }

                    // Empty state

                    Column {
                        anchors.centerIn: parent

                        spacing: 8

                        visible: root.wallpapers.length === 0 &&
                                 !root.scanning

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter

                            text: "󰸉"

                            font.family: root.iconFont
                            font.pixelSize: 34

                            color: root.muted
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter

                            text: "No wallpapers found"

                            font.family: root.uiFont
                            font.pixelSize: 15

                            color: root.textColor
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter

                            text: "Add images or use Browse"

                            font.family: root.uiFont
                            font.pixelSize: 12

                            color: root.muted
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
                        color: root.surface

                        border.width: 1
                        border.color: root.borderColor

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10

                            spacing: 8

                            Rectangle {
                                Layout.preferredWidth: 7
                                Layout.preferredHeight: 7

                                radius: 4

                                color: root.applying
                                    ? root.accent
                                    : root.success
                            }

                            Text {
                                Layout.fillWidth: true

                                text: root.statusMessage

                                font.family: root.uiFont
                                font.pixelSize: 11

                                color: root.muted

                                elide: Text.ElideRight
                            }
                        }
                    }

                    // Browse button

                    Rectangle {
                        Layout.preferredWidth: 100
                        Layout.preferredHeight: 42

                        radius: 12

                        color: browseMouse.containsMouse
                            ? root.hover
                            : root.card

                        border.width: 1
                        border.color: root.borderColor

                        Text {
                            anchors.centerIn: parent

                            text: "Browse"

                            font.family: root.uiFont
                            font.pixelSize: 13
                            font.weight: Font.Medium

                            color: root.textColor
                        }

                        MouseArea {
                            id: browseMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            enabled: !root.applying

                            onClicked: fileDialog.open()
                        }
                    }

                    // Apply button

                    Rectangle {
                        Layout.preferredWidth: 155
                        Layout.preferredHeight: 42

                        radius: 12

                        color: root.applying
                            ? "#75668f"
                            : applyMouse.containsMouse
                              ? "#cbbafa"
                              : root.accent

                        Text {
                            anchors.centerIn: parent

                            text: root.applying
                                ? "Applying..."
                                : "Apply Wallpaper"

                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: Font.Bold

                            color: "#211a31"
                        }

                        MouseArea {
                            id: applyMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            enabled: !root.applying &&
                                     root.selectedWallpaper !== ""

                            onClicked: root.applyWallpaper()
                        }
                    }
                }
            }
        }
    }

    // ================= STARTUP =================

    Component.onCompleted: {
        refreshWallpapers()
    }
}