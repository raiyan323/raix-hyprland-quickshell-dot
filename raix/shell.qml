//@ pragma IconTheme Raix-Icons

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    // ================= THEME =================

    readonly property color background: "#ed151d32"
    readonly property color searchBg: "#b010182c"
    readonly property color borderColor: "#505b80"

    readonly property color surface: "#25304a"
    readonly property color card: "#202940"
    readonly property color hoverColor: "#35405e"
    readonly property color selectedColor: "#404666"

    readonly property color purple: "#b59aff"
    readonly property color textColor: "#f0f1fa"
    readonly property color mutedColor: "#a3acc8"

    readonly property string uiFont: "Inter"
    readonly property string iconFont: "JetBrainsMono Nerd Font"

    readonly property int columns: 6
    readonly property int maxPinned: 12

    property bool allAppsPage: false
    property bool recommendedPage: false
    property bool powerMenu: false

    property int selectedIndex: -1

    property var apps: DesktopEntries.applications.values

    // ================= PINNED APPS =================

    readonly property var pinnedNames: [
        "Firefox",
        "WezTerm",
        "Files",
        "Visual Studio Code",
        "Neovim",
        "Blender",
        "Steam",
        "Discord",
        "Spotify",
        "Telegram",
        "GIMP",
        "MPV"
    ]

    // ================= SEARCH ALIASES =================

    readonly property var searchAliases: [
        {
            match: ["prism", "minecraft", "multimc", "modrinth"],
            keywords: "minecraft game gaming launcher java mods modpack"
        },
        {
            match: ["firefox", "chromium", "chrome", "brave"],
            keywords: "browser internet web search"
        },
        {
            match: ["code", "codium", "neovim", "nvim", "zed"],
            keywords: "code programming development editor ide rust"
        },
        {
            match: ["gimp", "krita", "inkscape"],
            keywords: "image photo drawing graphics editor"
        },
        {
            match: ["blender"],
            keywords: "3d modeling animation graphics"
        },
        {
            match: ["spotify", "rhythmbox", "audacious"],
            keywords: "music audio songs player"
        },
        {
            match: ["mpv", "vlc"],
            keywords: "video movie media player"
        },
        {
            match: ["steam", "lutris", "heroic"],
            keywords: "game gaming launcher"
        },
        {
            match: ["wezterm", "kitty", "alacritty", "foot"],
            keywords: "terminal shell console command"
        },
        {
            match: ["discord", "telegram"],
            keywords: "chat messaging communication"
        },
        {
            match: ["thunar", "dolphin", "nautilus", "files"],
            keywords: "file manager folders explorer"
        },
        {
            match: ["godot"],
            keywords: "game development engine editor"
        },
        {
            match: ["obs"],
            keywords: "screen recording streaming video"
        }
    ]

    // ================= SEARCH FUNCTIONS =================

    function normalize(value) {
        return String(value || "")
            .toLowerCase()
            .replace(/[^a-z0-9\u0080-\uFFFF]+/g, " ")
            .trim()
    }

    function safeText(value) {
        if (value === undefined || value === null)
            return ""

        if (Array.isArray(value))
            return value.join(" ")

        return String(value)
    }

    function getDescription(app) {
        if (!app)
            return ""

        return safeText(app.comment)
            || safeText(app.genericName)
            || "Application"
    }

    function getSearchText(app) {
        let name = normalize(app.name)
        let appId = normalize(app.id)

        let metadata = [
            app.name,
            app.genericName,
            app.comment,
            app.id,
            app.keywords,
            app.categories,
            app.startupClass
        ].map(safeText).join(" ")

        let aliases = ""

        for (let entry of searchAliases) {
            if (entry.match.some(word =>
                name.includes(word) ||
                appId.includes(word)
            )) {
                aliases += " " + entry.keywords
            }
        }

        return normalize(metadata + aliases)
    }

    function searchScore(app, query) {
        let name = normalize(app.name)
        let appId = normalize(app.id)
        let metadata = getSearchText(app)

        let words = query.split(/\s+/)
        let score = 0

        for (let word of words) {
            if (!metadata.includes(word))
                return -1

            if (name === word)
                score += 100
            else if (name.startsWith(word))
                score += 80
            else if (name.includes(word))
                score += 60
            else if (appId.includes(word))
                score += 40
            else
                score += 20
        }

        return score
    }

    // ================= SORTED APPS =================

    property var sortedApps: {
        return apps
            .filter(a => a.name && !a.noDisplay)
            .sort((a, b) =>
                a.name.localeCompare(b.name)
            )
    }

    // ================= PINNED APPS =================

    property var pinnedApps: {
        let result = []

        for (let name of pinnedNames) {
            let app = sortedApps.find(a =>
                a.name.toLowerCase() === name.toLowerCase()
            )

            if (app && !result.includes(app))
                result.push(app)
        }

        for (let app of sortedApps) {
            if (result.length >= maxPinned)
                break

            if (!result.includes(app))
                result.push(app)
        }

        return result.slice(0, maxPinned)
    }

    // ================= RECOMMENDED APPS =================

    property var recommendedApps: {
        return sortedApps.filter(
            a => !pinnedApps.includes(a)
        )
    }

    // ================= SEARCH RESULTS =================

    property var filteredApps: {
        let query = normalize(searchField.text)

        if (query.length === 0)
            return sortedApps

        return sortedApps
            .map(app => ({
                app: app,
                score: searchScore(app, query)
            }))
            .filter(result => result.score >= 0)
            .sort((a, b) =>
                b.score - a.score ||
                a.app.name.localeCompare(b.app.name)
            )
            .map(result => result.app)
    }

    property bool homePage:
        !allAppsPage &&
        !recommendedPage &&
        searchField.text.trim().length === 0

    property var listApps: {
        if (searchField.text.trim().length > 0)
            return filteredApps

        if (recommendedPage)
            return recommendedApps

        return sortedApps
    }

    // ================= POWER OPTIONS =================

    readonly property var powerOptions: [
        {
            name: "Lock",
            icon: "󰌾",
            cmd: ["qs", "-c", "raix-lock"]
        },
        {
            name: "Log out",
            icon: "󰍃",
            cmd: ["hyprctl", "dispatch", "exit"]
        },
        {
            name: "Restart",
            icon: "󰜉",
            cmd: ["systemctl", "reboot"]
        },
        {
            name: "Shut down",
            icon: "󰐥",
            cmd: ["systemctl", "poweroff"]
        }
    ]

    // ================= KEYBOARD NAVIGATION =================
    //
    // Home navigation:
    // 0 = All apps button
    // 1... = Pinned apps
    // Next = More button
    // Next = Recommended apps
    // Last = Power button
    //
    // Power menu uses its own selection index.

    property int pinnedStart: 1

    property int moreIndex:
        pinnedStart + pinnedApps.length

    property int recommendedStart:
        moreIndex + 1

    property int recommendedCount:
        Math.min(6, recommendedApps.length)

    property int powerIndex:
        recommendedStart + recommendedCount

    property int homeLastIndex: powerIndex

    property int powerSelected: 0

    function focusSearch() {
        searchField.forceActiveFocus()
    }

    function toggle() {
        if (launcher.visible) {
            closeLauncher()
        } else {
            allAppsPage = false
            recommendedPage = false
            powerMenu = false
            selectedIndex = -1
            powerSelected = 0

            searchField.text = ""

            launcher.visible = true
            focusSearch()
        }
    }

    function closeLauncher() {
        launcher.visible = false
        powerMenu = false
        selectedIndex = -1
    }

    function goHome() {
        allAppsPage = false
        recommendedPage = false
        powerMenu = false
        selectedIndex = -1

        searchField.text = ""

        focusSearch()
    }

    function openAllApps() {
        allAppsPage = true
        recommendedPage = false
        powerMenu = false
        selectedIndex = -1

        searchField.text = ""

        focusSearch()
    }

    function openRecommended() {
        recommendedPage = true
        allAppsPage = false
        powerMenu = false
        selectedIndex = -1

        searchField.text = ""

        focusSearch()
    }

    function launchApp(app) {
        if (!app)
            return

        app.execute()
        closeLauncher()
    }

    function runCommand(cmd) {
        Quickshell.execDetached(cmd)
        closeLauncher()
    }

    function togglePower() {
        powerMenu = !powerMenu

        if (powerMenu)
            powerSelected = 0

        focusSearch()
    }

    function activateSelection() {
        if (powerMenu) {
            if (powerOptions[powerSelected])
                runCommand(powerOptions[powerSelected].cmd)

            return
        }

        if (!homePage) {
            if (selectedIndex >= 0 &&
                selectedIndex < listApps.length) {
                launchApp(listApps[selectedIndex])
            } else if (listApps.length > 0) {
                launchApp(listApps[0])
            }

            return
        }

        if (selectedIndex === 0) {
            openAllApps()
        } else if (
            selectedIndex >= pinnedStart &&
            selectedIndex < moreIndex
        ) {
            launchApp(
                pinnedApps[selectedIndex - pinnedStart]
            )
        } else if (selectedIndex === moreIndex) {
            openRecommended()
        } else if (
            selectedIndex >= recommendedStart &&
            selectedIndex < powerIndex
        ) {
            launchApp(
                recommendedApps[
                    selectedIndex - recommendedStart
                ]
            )
        } else if (selectedIndex === powerIndex) {
            togglePower()
        }
    }

    function moveSelection(direction) {
        // Power menu navigation

        if (powerMenu) {
            if (direction === "up")
                powerSelected = Math.max(0, powerSelected - 1)

            if (direction === "down")
                powerSelected = Math.min(
                    powerOptions.length - 1,
                    powerSelected + 1
                )

            if (direction === "left")
                powerMenu = false

            return
        }

        // Search results / All apps / Recommended list

        if (!homePage) {
            if (listApps.length === 0)
                return

            if (selectedIndex < 0) {
                selectedIndex = 0
            } else if (direction === "up") {
                selectedIndex = Math.max(0, selectedIndex - 1)
            } else if (direction === "down") {
                selectedIndex = Math.min(
                    listApps.length - 1,
                    selectedIndex + 1
                )
            }

            appList.positionViewAtIndex(
                selectedIndex,
                ListView.Contain
            )

            return
        }

        // Home page navigation

        if (selectedIndex < 0) {
            selectedIndex = pinnedApps.length > 0
                ? pinnedStart
                : 0

            return
        }

        let i = selectedIndex

        if (i === 0) {
            if (direction === "down")
                i = pinnedApps.length > 0
                    ? pinnedStart
                    : moreIndex
        }

        // Pinned grid

        else if (i >= pinnedStart && i < moreIndex) {
            let p = i - pinnedStart
            let row = Math.floor(p / columns)
            let col = p % columns

            if (direction === "right" &&
                col < columns - 1 &&
                p + 1 < pinnedApps.length) {
                i++
            }

            else if (direction === "left" && col > 0) {
                i--
            }

            else if (direction === "up") {
                i = row === 0
                    ? 0
                    : i - columns
            }

            else if (direction === "down") {
                if (p + columns < pinnedApps.length)
                    i += columns
                else
                    i = moreIndex
            }
        }

        // Recommended header

        else if (i === moreIndex) {
            if (direction === "up" && pinnedApps.length > 0) {
                i = pinnedStart +
                    Math.max(0, pinnedApps.length - columns)
            }

            else if (direction === "down") {
                i = recommendedCount > 0
                    ? recommendedStart
                    : powerIndex
            }
        }

        // Recommended grid: 2 columns

        else if (
            i >= recommendedStart &&
            i < powerIndex
        ) {
            let r = i - recommendedStart

            if (direction === "right" &&
                r % 2 === 0 &&
                r + 1 < recommendedCount) {
                i++
            }

            else if (direction === "left" && r % 2 === 1) {
                i--
            }

            else if (direction === "up") {
                i = r < 2
                    ? moreIndex
                    : i - 2
            }

            else if (direction === "down") {
                i = r + 2 < recommendedCount
                    ? i + 2
                    : powerIndex
            }
        }

        // Footer

        else if (i === powerIndex) {
            if (direction === "up") {
                i = recommendedCount > 0
                    ? recommendedStart + recommendedCount - 1
                    : moreIndex
            }

            if (direction === "right" ||
                direction === "left") {
                togglePower()
            }
        }

        selectedIndex = i

        homeScroll.ensureVisible()
    }

    function handleKey(event) {
        if (event.key === Qt.Key_Escape) {
            if (powerMenu)
                powerMenu = false
            else if (!homePage)
                goHome()
            else
                closeLauncher()

            event.accepted = true
            return
        }

        if (event.key === Qt.Key_Return ||
            event.key === Qt.Key_Enter) {
            activateSelection()
            event.accepted = true
            return
        }

        if (event.key === Qt.Key_Down) {
            moveSelection("down")
            event.accepted = true
            return
        }

        if (event.key === Qt.Key_Up) {
            moveSelection("up")
            event.accepted = true
            return
        }

        // Keep normal text editing when typing.

        if (event.key === Qt.Key_Left ||
            event.key === Qt.Key_Right) {

            if (searchField.text.length === 0 || powerMenu) {
                moveSelection(
                    event.key === Qt.Key_Left
                        ? "left"
                        : "right"
                )

                event.accepted = true
            }
        }

        if (event.key === Qt.Key_Tab) {
            moveSelection("down")
            event.accepted = true
        }

        if (event.key === Qt.Key_Backtab) {
            moveSelection("up")
            event.accepted = true
        }
    }

    // ================= IPC =================

    IpcHandler {
        target: "raix"

        function toggle(): void {
            root.toggle()
        }
    }

    // ================= LAUNCHER WINDOW =================

    PanelWindow {
        id: launcher

        visible: false

        implicitWidth: 680
        implicitHeight: 610

        anchors {
            bottom: true
        }

        margins.bottom: 55

        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // ================= MAIN PANEL =================

        Rectangle {
            id: mainPanel

            anchors.fill: parent

            radius: 22
            color: root.background

            border.width: 1
            border.color: root.borderColor

            clip: true

            // ================= GLASS GRADIENT =================

            Rectangle {
                anchors.fill: parent
                radius: 22

                opacity: 0.1

                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: "#354260"
                    }

                    GradientStop {
                        position: 0.35
                        color: "#202b46"
                    }

                    GradientStop {
                        position: 0.75
                        color: "#18223a"
                    }

                    GradientStop {
                        position: 1.0
                        color: "#222b44"
                    }
                }
            }

            // ================= TOP HIGHLIGHT =================

            Rectangle {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter

                width: parent.width - 48
                height: 1

                color: "#607c8aaf"
            }

            // ================= MAIN LAYOUT =================
            //
            // Search and footer have fixed heights.
            // Only the middle content can scroll.

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22

                spacing: 14

                // ================= SEARCH BAR =================

                Rectangle {
                    Layout.fillWidth: true

                    Layout.minimumHeight: 50
                    Layout.preferredHeight: 50
                    Layout.maximumHeight: 50

                    radius: 13
                    color: root.searchBg

                    border.width: 1
                    border.color: searchField.activeFocus
                        ? "#64709b"
                        : "#485574"

                    RowLayout {
                        anchors.fill: parent

                        anchors.leftMargin: 16
                        anchors.rightMargin: 14

                        spacing: 12

                        Text {
                            text: "󰍉"

                            color: root.textColor

                            font.family: root.iconFont
                            font.pixelSize: 23
                        }

                        TextField {
                            id: searchField

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            placeholderText: "Search for apps..."
                            placeholderTextColor: root.mutedColor

                            color: root.textColor

                            font.family: root.uiFont
                            font.pixelSize: 15

                            background: Item {}

                            selectByMouse: true

                            onTextChanged: {
                                root.selectedIndex =
                                    text.trim().length > 0 ? 0 : -1

                                root.powerMenu = false

                                if (appList.count > 0)
                                    appList.positionViewAtBeginning()
                            }

                            Keys.onPressed: event => {
                                root.handleKey(event)
                            }
                        }

                        Text {
                            visible: searchField.text.length > 0

                            text: "󰅖"
                            color: root.mutedColor

                            font.family: root.iconFont
                            font.pixelSize: 19

                            MouseArea {
                                anchors.fill: parent

                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    searchField.clear()
                                    root.focusSearch()
                                }
                            }
                        }
                    }
                }

                // ================= CONTENT =================
                //
                // This area gets all remaining space.
                // Footer is outside this area.

                Item {
                    id: contentArea

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Layout.minimumHeight: 0

                    clip: true

                    // ================= HOME SCROLL =================

                    Flickable {
                        id: homeScroll

                        anchors.fill: parent

                        visible: root.homePage

                        contentWidth: width
                        contentHeight: homeContent.implicitHeight

                        clip: true

                        boundsBehavior: Flickable.StopAtBounds

                        flickableDirection: Flickable.VerticalFlick

                        function ensureVisible() {
                            if (!root.homePage)
                                return

                            let item = null

                            if (root.selectedIndex === 0) {
                                item = pinnedHeader
                            } else if (
                                root.selectedIndex >= root.pinnedStart &&
                                root.selectedIndex < root.moreIndex
                            ) {
                                item = pinnedRepeater.itemAt(
                                    root.selectedIndex - root.pinnedStart
                                )
                            } else if (
                                root.selectedIndex === root.moreIndex
                            ) {
                                item = recommendedHeader
                            } else if (
                                root.selectedIndex >= root.recommendedStart &&
                                root.selectedIndex < root.powerIndex
                            ) {
                                item = recommendedRepeater.itemAt(
                                    root.selectedIndex -
                                    root.recommendedStart
                                )
                            }

                            if (!item)
                                return

                            let pos = item.mapToItem(
                                homeContent, 0, 0
                            )

                            if (pos.y < contentY)
                                contentY = pos.y

                            if (pos.y + item.height > contentY + height)
                                contentY = pos.y + item.height - height

                            contentY = Math.max(
                                0,
                                Math.min(
                                    contentY,
                                    Math.max(0, contentHeight - height)
                                )
                            )
                        }

                        Column {
                            id: homeContent

                            width: homeScroll.width
                            spacing: 12

                            // ================= PINNED HEADER =================

                            Item {
                                id: pinnedHeader

                                width: parent.width
                                height: 34

                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 10

                                    Rectangle {
                                        Layout.preferredWidth: 5
                                        Layout.preferredHeight: 23

                                        radius: 3
                                        color: root.purple
                                    }

                                    Text {
                                        text: "Pinned"

                                        color: root.textColor

                                        font.family: root.uiFont
                                        font.pixelSize: 19
                                        font.weight: Font.DemiBold
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 96
                                        Layout.preferredHeight: 30

                                        radius: 15

                                        color: allAppsMouse.containsMouse ||
                                               root.selectedIndex === 0
                                            ? root.selectedColor
                                            : "#35405b"

                                        border.width: 1
                                        border.color: "#485573"

                                        Text {
                                            anchors.centerIn: parent

                                            text: "All apps  ›"
                                            color: root.textColor

                                            font.family: root.uiFont
                                            font.pixelSize: 12
                                        }

                                        MouseArea {
                                            id: allAppsMouse

                                            anchors.fill: parent

                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor

                                            onClicked: root.openAllApps()
                                        }
                                    }
                                }
                            }

                            // ================= PINNED GRID =================

                            GridLayout {
                                width: parent.width

                                columns: root.columns
                                columnSpacing: 6
                                rowSpacing: 6

                                Repeater {
                                    id: pinnedRepeater

                                    model: root.pinnedApps

                                    delegate: Rectangle {
                                        id: pinnedApp

                                        required property var modelData
                                        required property int index

                                        property int navIndex:
                                            root.pinnedStart + index

                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 90
                                        Layout.minimumHeight: 78
                                        Layout.preferredHeight: 78
                                        Layout.maximumHeight: 78

                                        radius: 12

                                        color: root.selectedIndex === navIndex
                                            ? root.selectedColor
                                            : pinnedMouse.containsMouse
                                                ? root.hoverColor
                                                : "transparent"

                                        Behavior on color {
                                            ColorAnimation {
                                                duration: 120
                                            }
                                        }

                                        Column {
                                            anchors.centerIn: parent

                                            width: parent.width - 8
                                            spacing: 6

                                            Image {
                                                anchors.horizontalCenter:
                                                    parent.horizontalCenter

                                                width: 42
                                                height: 42

                                                source: Quickshell.iconPath(
                                                    pinnedApp.modelData.icon
                                                )

                                                fillMode: Image.PreserveAspectFit
                                                asynchronous: true
                                            }

                                            Text {
                                                width: parent.width

                                                text: pinnedApp.modelData.name
                                                color: root.textColor

                                                font.family: root.uiFont
                                                font.pixelSize: 12

                                                horizontalAlignment: Text.AlignHCenter
                                                elide: Text.ElideRight
                                            }
                                        }

                                        MouseArea {
                                            id: pinnedMouse

                                            anchors.fill: parent

                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor

                                            onClicked: {
                                                root.launchApp(
                                                    pinnedApp.modelData
                                                )
                                            }
                                        }
                                    }
                                }
                            }

                            // ================= RECOMMENDED HEADER =================

                            Item {
                                id: recommendedHeader

                                width: parent.width
                                height: 34

                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 10

                                    Rectangle {
                                        Layout.preferredWidth: 5
                                        Layout.preferredHeight: 23

                                        radius: 3
                                        color: root.purple
                                    }

                                    Text {
                                        text: "Recommended"

                                        color: root.textColor

                                        font.family: root.uiFont
                                        font.pixelSize: 19
                                        font.weight: Font.DemiBold
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 76
                                        Layout.preferredHeight: 30

                                        radius: 15

                                        color: moreMouse.containsMouse ||
                                               root.selectedIndex === root.moreIndex
                                            ? root.selectedColor
                                            : "#35405b"

                                        border.width: 1
                                        border.color: "#485573"

                                        Text {
                                            anchors.centerIn: parent

                                            text: "More  ›"
                                            color: root.textColor

                                            font.family: root.uiFont
                                            font.pixelSize: 12
                                        }

                                        MouseArea {
                                            id: moreMouse

                                            anchors.fill: parent

                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor

                                            onClicked: root.openRecommended()
                                        }
                                    }
                                }
                            }

                            // ================= RECOMMENDED GRID =================

                            GridLayout {
                                width: parent.width

                                columns: 2
                                columnSpacing: 12
                                rowSpacing: 4

                                Repeater {
                                    id: recommendedRepeater

                                    model: root.recommendedApps.slice(0, 6)

                                    delegate: Rectangle {
                                        id: recommendedApp

                                        required property var modelData
                                        required property int index

                                        property int navIndex:
                                            root.recommendedStart + index

                                        Layout.fillWidth: true

                                        Layout.minimumHeight: 48
                                        Layout.preferredHeight: 48
                                        Layout.maximumHeight: 48

                                        radius: 10

                                        color: root.selectedIndex === navIndex
                                            ? root.selectedColor
                                            : recommendedMouse.containsMouse
                                                ? root.hoverColor
                                                : "transparent"

                                        Behavior on color {
                                            ColorAnimation {
                                                duration: 120
                                            }
                                        }

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 5

                                            spacing: 12

                                            Image {
                                                Layout.preferredWidth: 34
                                                Layout.preferredHeight: 34

                                                source: Quickshell.iconPath(
                                                    recommendedApp.modelData.icon
                                                )

                                                fillMode: Image.PreserveAspectFit
                                                asynchronous: true
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2

                                                Text {
                                                    Layout.fillWidth: true

                                                    text: recommendedApp.modelData.name
                                                    color: root.textColor

                                                    font.family: root.uiFont
                                                    font.pixelSize: 13

                                                    elide: Text.ElideRight
                                                }

                                                Text {
                                                    Layout.fillWidth: true

                                                    text: root.getDescription(
                                                        recommendedApp.modelData
                                                    )

                                                    color: root.mutedColor

                                                    font.family: root.uiFont
                                                    font.pixelSize: 11

                                                    elide: Text.ElideRight
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: recommendedMouse

                                            anchors.fill: parent

                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor

                                            onClicked: {
                                                root.launchApp(
                                                    recommendedApp.modelData
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ================= ALL APPS / SEARCH PAGE =================

                    ColumnLayout {
                        anchors.fill: parent

                        visible: !root.homePage

                        spacing: 10

                        // ================= PAGE HEADER =================

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 34

                            spacing: 10

                            Rectangle {
                                Layout.preferredWidth: 5
                                Layout.preferredHeight: 23

                                radius: 3
                                color: root.purple
                            }

                            Text {
                                text: searchField.text.trim().length > 0
                                    ? "Search results"
                                    : root.recommendedPage
                                        ? "Recommended"
                                        : "All apps"

                                color: root.textColor

                                font.family: root.uiFont
                                font.pixelSize: 19
                                font.weight: Font.DemiBold
                            }

                            Item {
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                Layout.preferredWidth: 76
                                Layout.preferredHeight: 30

                                radius: 15

                                color: backMouse.containsMouse
                                    ? root.hoverColor
                                    : root.surface

                                Text {
                                    anchors.centerIn: parent

                                    text: "‹ Back"
                                    color: root.textColor

                                    font.family: root.uiFont
                                    font.pixelSize: 12
                                }

                                MouseArea {
                                    id: backMouse

                                    anchors.fill: parent

                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor

                                    onClicked: root.goHome()
                                }
                            }
                        }

                        // ================= EMPTY STATE =================

                        Text {
                            visible: root.listApps.length === 0

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            text: "No applications found"

                            color: root.mutedColor

                            font.family: root.uiFont
                            font.pixelSize: 15

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        // ================= APPLICATION LIST =================

                        ListView {
                            id: appList

                            visible: root.listApps.length > 0

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 0

                            clip: true
                            spacing: 5

                            model: root.listApps

                            boundsBehavior: Flickable.StopAtBounds

                            delegate: Rectangle {
                                id: listApp

                                required property var modelData
                                required property int index

                                width: appList.width
                                height: 54

                                radius: 11

                                color: root.selectedIndex === index
                                    ? root.selectedColor
                                    : listMouse.containsMouse
                                        ? root.hoverColor
                                        : "transparent"

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 120
                                    }
                                }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 8

                                    spacing: 14

                                    Image {
                                        Layout.preferredWidth: 36
                                        Layout.preferredHeight: 36

                                        source: Quickshell.iconPath(
                                            listApp.modelData.icon
                                        )

                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2

                                        Text {
                                            Layout.fillWidth: true

                                            text: listApp.modelData.name
                                            color: root.textColor

                                            font.family: root.uiFont
                                            font.pixelSize: 14
                                            font.weight: Font.Medium

                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            Layout.fillWidth: true

                                            text: root.getDescription(
                                                listApp.modelData
                                            )

                                            color: root.mutedColor

                                            font.family: root.uiFont
                                            font.pixelSize: 11

                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                MouseArea {
                                    id: listMouse

                                    anchors.fill: parent

                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor

                                    onClicked: {
                                        root.launchApp(
                                            listApp.modelData
                                        )
                                    }
                                }
                            }
                        }
                    }
                }

                // ================= FOOTER SEPARATOR =================

                Rectangle {
                    Layout.fillWidth: true

                    Layout.minimumHeight: 1
                    Layout.preferredHeight: 1
                    Layout.maximumHeight: 1

                    color: "#46516e"
                }

                // ================= FIXED FOOTER =================
                //
                // Fixed height: recommended section cannot
                // shrink or push this footer.

                Item {
                    id: footer

                    Layout.fillWidth: true

                    Layout.minimumHeight: 46
                    Layout.preferredHeight: 46
                    Layout.maximumHeight: 46

                    RowLayout {
                        anchors.fill: parent

                        anchors.leftMargin: 4
                        anchors.rightMargin: 4

                        spacing: 12

                        // ================= PROFILE =================

                        Rectangle {
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 40

                            radius: 20

                            color: "#424c6a"

                            border.width: 1
                            border.color: "#657094"

                            clip: true

                            Text {
                                anchors.centerIn: parent

                                text: "󰀄"
                                color: root.purple

                                font.family: root.iconFont
                                font.pixelSize: 22
                            }
                        }

                        Text {
                            text: "Raiyan"
                            color: root.textColor

                            font.family: root.uiFont
                            font.pixelSize: 15
                            font.weight: Font.Medium
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        // ================= POWER BUTTON =================

                        Rectangle {
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 40

                            radius: 20

                            color: powerMouse.containsMouse ||
                                   root.powerMenu ||
                                   root.selectedIndex === root.powerIndex
                                ? root.selectedColor
                                : "#35405b"

                            border.width: 1
                            border.color: "#4c597a"

                            Behavior on color {
                                ColorAnimation {
                                    duration: 120
                                }
                            }

                            Text {
                                anchors.centerIn: parent

                                text: "󰐥"
                                color: root.textColor

                                font.family: root.iconFont
                                font.pixelSize: 21
                            }

                            MouseArea {
                                id: powerMouse

                                anchors.fill: parent

                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor

                                onClicked: root.togglePower()
                            }
                        }
                    }
                }
            }

            // ================= POWER POPUP =================

            Rectangle {
                id: powerPopup

                visible: root.powerMenu

                z: 100

                width: 180
                height: powerColumn.implicitHeight + 16

                anchors.right: parent.right
                anchors.bottom: parent.bottom

                anchors.rightMargin: 24
                anchors.bottomMargin: 78

                radius: 15

                color: "#f0212a42"

                border.width: 1
                border.color: "#596585"

                Column {
                    id: powerColumn

                    anchors.fill: parent
                    anchors.margins: 8

                    spacing: 3

                    Repeater {
                        model: root.powerOptions

                        delegate: Rectangle {
                            id: powerItem

                            required property var modelData
                            required property int index

                            width: powerColumn.width
                            height: 36

                            radius: 8

                            color: root.powerSelected === index ||
                                   itemMouse.containsMouse
                                ? root.selectedColor
                                : "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10

                                spacing: 12

                                Text {
                                    text: powerItem.modelData.icon
                                    color: root.textColor

                                    font.family: root.iconFont
                                    font.pixelSize: 19
                                }

                                Text {
                                    text: powerItem.modelData.name
                                    color: root.textColor

                                    font.family: root.uiFont
                                    font.pixelSize: 13
                                }
                            }

                            MouseArea {
                                id: itemMouse

                                anchors.fill: parent

                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor

                                onEntered: {
                                    root.powerSelected = powerItem.index
                                }

                                onClicked: {
                                    root.runCommand(
                                        powerItem.modelData.cmd
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }
} 