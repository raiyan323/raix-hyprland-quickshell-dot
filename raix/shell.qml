//@ pragma IconTheme Raix-Icons

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    // ================= CONFIG =================

    property color backgroundColor: "#171b22"
    property real backgroundOpacity: 0.92

    property color foreground: "#e4e8ef"
    property color muted: "#aab2be"

    property color borderColor: "#454d59"
    property int borderWidth: 1

    property color accentColor: "#aabccc"

    property string uiFont: "JetBrainsMono Nerd Font"
    property int fontSize: 14

    property int launcherWidth: 680
    property int launcherHeight: 610
    property int bottomMargin: 55
    property int cornerRadius: 26

    property int iconSize: 42
    property int columns: 6
    property int maxPinned: 12

    property int padding: 22
    property int spacing: 14

    // ================= SEARCH BAR CONFIG =================

    property color searchBackground: "#151a23"
    property real searchOpacity: 0.85

    property int searchRadius: 14

    property color searchBorderColor: "#343e4d"
    property int searchBorderWidth: 1

    property color searchTextColor: "#e4e8ef"
    property color searchPlaceholderColor: "#8792a2"

    property int searchHeight: 48
    property int searchPadding: 14
    property int searchIconSize: 20
    property int searchMargin: 0

    readonly property color searchGlass: Qt.rgba(
        searchBackground.r,
        searchBackground.g,
        searchBackground.b,
        searchOpacity
    )

    // ================= THEME =================

    readonly property color glass: Qt.rgba(
        backgroundColor.r,
        backgroundColor.g,
        backgroundColor.b,
        backgroundOpacity
    )

    readonly property color separatorColor: Qt.rgba(
        foreground.r,
        foreground.g,
        foreground.b,
        0.22
    )

    readonly property color active: Qt.rgba(
        accentColor.r,
        accentColor.g,
        accentColor.b,
        0.22
    )

    readonly property color hover: Qt.rgba(
        foreground.r,
        foreground.g,
        foreground.b,
        0.09
    )

    // ================= LIVE CONFIG =================

    
FileView {
    id: launcherConfig

    path: Quickshell.env("HOME") +
          "/.config/quickshell/raix-settings/launcher.json"

    watchChanges: true

    onFileChanged: reload()

    onLoaded: {
        try {
            const d = JSON.parse(text())

            root.backgroundColor = d.backgroundColor ?? "#171b22"
            root.backgroundOpacity = Math.max(
                0, Math.min(1, d.backgroundOpacity ?? 0.75)
            )

            root.foreground =
                d.launcherForeground ?? d.foreground ?? "#e4e8ef"

            root.muted =
                d.launcherMuted ?? d.muted ?? "#aabccc"

            root.borderColor =
                d.launcherBorderColor ?? d.borderColor ?? "#303844"

            root.borderWidth = Math.max(
                0,
                Math.min(
                    5,
                    d.launcherBorderWidth ?? d.borderWidth ?? 3
                )
            )

            root.accentColor = d.accentColor ?? "#aabccc"
            root.uiFont = d.uiFont ?? "JetBrainsMono Nerd Font"

            root.fontSize = Math.max(
                10,
                Math.min(
                    24,
                    d.launcherFontSize ?? d.fontSize ?? 16
                )
            )

            root.launcherWidth = Math.max(
                400, Math.min(1200, d.launcherWidth ?? 648)
            )

            root.launcherHeight = Math.max(
                350, Math.min(1000, d.launcherHeight ?? 586)
            )

            root.bottomMargin = Math.max(
                0, Math.min(200, d.bottomMargin ?? 49)
            )

            root.cornerRadius = Math.max(
                0, Math.min(60, d.cornerRadius ?? 22)
            )

            root.padding = Math.max(
                8, Math.min(40, d.padding ?? 23)
            )

            root.spacing = Math.max(
                4, Math.min(24, d.spacing ?? 14)
            )

            root.iconSize = Math.max(
                20, Math.min(80, d.iconSize ?? 46)
            )

            root.columns = Math.max(
                3, Math.min(8, d.columns ?? 6)
            )

            root.maxPinned = Math.max(
                6, Math.min(24, d.maxPinned ?? 18)
            )

            root.searchBackground =
                d.searchBackground ?? "#151a23"

            root.searchOpacity = Math.max(
                0, Math.min(1, d.searchOpacity ?? 0.85)
            )

            root.searchRadius = Math.max(
                0, Math.min(40, d.searchRadius ?? 14)
            )

            root.searchBorderColor =
                d.searchBorderColor ?? "#343e4d"

            root.searchBorderWidth = Math.max(
                0, Math.min(5, d.searchBorderWidth ?? 1)
            )

            root.searchTextColor =
                d.searchTextColor ?? "#e4e8ef"

            root.searchPlaceholderColor =
                d.searchPlaceholderColor ?? "#8792a2"

            root.searchHeight = Math.max(
                32, Math.min(80, d.searchHeight ?? 48)
            )

            root.searchPadding = Math.max(
                0, Math.min(32, d.searchPadding ?? 14)
            )

            root.searchIconSize = Math.max(
                12, Math.min(36, d.searchIconSize ?? 20)
            )

            root.searchMargin = Math.max(
                0, Math.min(40, d.searchMargin ?? 0)
            )

            console.log("Raix Launcher: config loaded")

        } catch (e) {
            console.warn("Raix Launcher config:", e)
        }
    }

    onLoadFailed: error => {
        console.warn("Raix Launcher: config load failed", error)
    }
}


    // ================= APPLICATION MODEL =================

    property var apps: []

    function refreshApps() {
        root.apps = DesktopEntries.applications.values.slice()

        console.log(
            "Raix Launcher: loaded",
            root.apps.length,
            "applications"
        )
    }

    Connections {
        target: DesktopEntries

        function onApplicationsChanged() {
            root.refreshApps()
        }
    }

    Component.onCompleted: {
        Qt.callLater(function() {
            root.refreshApps()
        })
    }

    // ================= STATE =================

    property bool allAppsPage: false
    property bool recommendedPage: false
    property bool powerMenu: false

    property int selectedIndex: -1
    property int powerSelected: 0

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

    // ================= SEARCH =================

    function normalize(value) {
        return String(value ?? "")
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

        return safeText(app.comment) ||
               safeText(app.genericName) ||
               "Application"
    }

    function getSearchText(app) {
        if (!app)
            return ""

        let values = [
            app.name,
            app.id,
            app.genericName,
            app.comment,
            app.keywords,
            app.categories,
            app.startupClass,
            app.execString,
            app.command
        ]

        let meta = values.map(safeText).join(" ")

        const name = normalize(app.name)
        const appId = normalize(app.id)

        for (const entry of searchAliases) {
            if (entry.match.some(word =>
                name.includes(word) || appId.includes(word)
            )) {
                meta += " " + entry.keywords
            }
        }

        return normalize(meta)
    }

    function searchScore(app, query) {
        const name = normalize(app.name)
        const appId = normalize(app.id)
        const meta = getSearchText(app)

        if (!name || !meta)
            return -1

        const words = normalize(query).split(/\s+/).filter(Boolean)

        if (words.length === 0)
            return 0

        let score = 0

        for (const word of words) {
            if (!meta.includes(word))
                return -1

            if (name === word)
                score += 150
            else if (name.startsWith(word))
                score += 120
            else if (name.includes(word))
                score += 100
            else if (appId.includes(word))
                score += 80
            else
                score += 30
        }

        return score
    }

    function findPinned(name) {
        const target = normalize(name)

        return sortedApps.find(
            app => normalize(app.name) === target
        ) || sortedApps.find(
            app => normalize(app.name + " " + app.id).includes(target)
        )
    }

    property var sortedApps: {
        const list = Array.from(apps || [])

        return list
            .filter(app => app && app.name && !app.noDisplay)
            .sort((a, b) =>
                String(a.name).localeCompare(String(b.name))
            )
    }

    property var pinnedApps: {
        let result = []

        for (const name of pinnedNames) {
            const app = findPinned(name)

            if (app && !result.includes(app))
                result.push(app)
        }

        for (const app of sortedApps) {
            if (result.length >= maxPinned)
                break

            if (!result.includes(app))
                result.push(app)
        }

        return result.slice(0, maxPinned)
    }

    property var recommendedApps:
        sortedApps.filter(app => !pinnedApps.includes(app))

    property var filteredApps: {
        const query = normalize(searchField.text)

        if (!query)
            return sortedApps

        let results = []

        for (const app of sortedApps) {
            const score = searchScore(app, query)

            if (score >= 0) {
                results.push({
                    app: app,
                    score: score
                })
            }
        }

        results.sort((a, b) => {
            if (b.score !== a.score)
                return b.score - a.score

            return String(a.app.name).localeCompare(
                String(b.app.name)
            )
        })

        return results.map(result => result.app)
    }

    property bool homePage:
        !allAppsPage &&
        !recommendedPage &&
        searchField.text.trim().length === 0

    property var listApps:
        searchField.text.trim().length > 0
            ? filteredApps
            : recommendedPage
                ? recommendedApps
                : sortedApps

    property int pinnedStart: 1
    property int moreIndex: pinnedStart + pinnedApps.length
    property int recommendedStart: moreIndex + 1

    property int recommendedCount:
        Math.min(6, recommendedApps.length)

    property int powerIndex:
        recommendedStart + recommendedCount

    // ================= ACTIONS =================

    function focusSearch() {
        searchField.forceActiveFocus()
    }

    function resetPage(all, recommended) {
        allAppsPage = all
        recommendedPage = recommended
        powerMenu = false
        searchField.text = ""
        selectedIndex = -1
        focusSearch()
    }

    function toggle() {
        if (launcher.visible) {
            closeLauncher()
            return
        }

        launcher.visible = true
        resetPage(false, false)
        homeScroll.contentY = 0

        Qt.callLater(focusSearch)
    }

    function closeLauncher() {
        launcher.visible = false
        powerMenu = false
        selectedIndex = -1
    }

    function launchApp(app) {
        if (!app)
            return

        if (app.runInTerminal) {
            let cmd = ["wezterm", "start", "--"]

            const appCommand = app.command || []

            for (let i = 0; i < appCommand.length; i++)
                cmd.push(appCommand[i])

            Quickshell.execDetached(cmd)
        } else {
            app.execute()
        }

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
        const i = selectedIndex

        if (powerMenu) {
            runCommand(powerOptions[powerSelected].cmd)
        }

        else if (!homePage) {
            if (listApps.length > 0) {
                launchApp(listApps[
                    i >= 0 && i < listApps.length ? i : 0
                ])
            }
        }

        else if (i === 0) {
            resetPage(true, false)
        }

        else if (i >= pinnedStart && i < moreIndex) {
            launchApp(pinnedApps[i - pinnedStart])
        }

        else if (i === moreIndex) {
            resetPage(false, true)
        }

        else if (i >= recommendedStart && i < powerIndex) {
            launchApp(recommendedApps[i - recommendedStart])
        }

        else if (i === powerIndex) {
            togglePower()
        }
    }

    function moveSelection(dir) {
        if (powerMenu) {
            if (dir === "up")
                powerSelected = Math.max(0, powerSelected - 1)

            else if (dir === "down")
                powerSelected = Math.min(
                    powerOptions.length - 1,
                    powerSelected + 1
                )

            else if (dir === "left")
                powerMenu = false

            return
        }

        if (!homePage) {
            if (listApps.length === 0)
                return

            if (selectedIndex < 0)
                selectedIndex = 0

            else if (dir === "up")
                selectedIndex = Math.max(0, selectedIndex - 1)

            else if (dir === "down")
                selectedIndex = Math.min(
                    listApps.length - 1,
                    selectedIndex + 1
                )

            appList.positionViewAtIndex(
                selectedIndex, ListView.Contain
            )

            return
        }

        let i = selectedIndex

        if (i < 0) {
            i = pinnedApps.length > 0 ? pinnedStart : 0

        } else if (i === 0) {
            if (dir === "down")
                i = pinnedApps.length > 0
                    ? pinnedStart : moreIndex

        } else if (i < moreIndex) {
            const p = i - pinnedStart
            const col = p % columns

            if (dir === "right" &&
                col < columns - 1 &&
                p + 1 < pinnedApps.length)
                i++

            else if (dir === "left" && col > 0)
                i--

            else if (dir === "up")
                i = p < columns ? 0 : i - columns

            else if (dir === "down")
                i = p + columns < pinnedApps.length
                    ? i + columns : moreIndex

        } else if (i === moreIndex) {
            if (dir === "up" && pinnedApps.length > 0)
                i = pinnedStart +
                    Math.max(0, pinnedApps.length - columns)

            else if (dir === "down")
                i = recommendedCount > 0
                    ? recommendedStart : powerIndex

        } else if (i < powerIndex) {
            const r = i - recommendedStart

            if (dir === "right" &&
                r % 2 === 0 &&
                r + 1 < recommendedCount)
                i++

            else if (dir === "left" && r % 2 === 1)
                i--

            else if (dir === "up")
                i = r < 2 ? moreIndex : i - 2

            else if (dir === "down")
                i = r + 2 < recommendedCount
                    ? i + 2 : powerIndex

        } else {
            if (dir === "up")
                i = recommendedCount > 0
                    ? powerIndex - 1 : moreIndex

            else if (dir === "left" || dir === "right")
                togglePower()
        }

        selectedIndex = i
        homeScroll.ensureVisible()
    }

    function handleKey(event) {
        const k = event.key

        if (k === Qt.Key_Escape) {
            if (powerMenu)
                powerMenu = false
            else if (!homePage)
                resetPage(false, false)
            else
                closeLauncher()

        } else if (k === Qt.Key_Return || k === Qt.Key_Enter) {
            activateSelection()

        } else if (k === Qt.Key_Down || k === Qt.Key_Tab) {
            moveSelection("down")

        } else if (k === Qt.Key_Up || k === Qt.Key_Backtab) {
            moveSelection("up")

        } else if (
            (k === Qt.Key_Left || k === Qt.Key_Right) &&
            (searchField.text.length === 0 || powerMenu)
        ) {
            moveSelection(k === Qt.Key_Left ? "left" : "right")

        } else {
            return
        }

        event.accepted = true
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

        implicitWidth: root.launcherWidth
        implicitHeight: root.launcherHeight

        anchors {
            bottom: true
        }

        margins.bottom: root.bottomMargin

        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "raix-launcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Rectangle {
            anchors.fill: parent

            radius: root.cornerRadius
            color: root.glass

            border.width: root.borderWidth
            border.color: root.borderColor

            antialiasing: true
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: root.padding

                spacing: root.spacing

                // ================= SEARCH =================

                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.searchMargin
                    Layout.rightMargin: root.searchMargin
                    Layout.preferredHeight: root.searchHeight

                    radius: root.searchRadius
                    color: root.searchGlass

                    border.width: root.searchBorderWidth
                    border.color: root.searchBorderColor

                    RowLayout {
                        anchors.fill: parent

                        anchors.leftMargin: root.searchPadding
                        anchors.rightMargin: root.searchPadding

                        spacing: 12

                        Glyph {
                            text: "󰍉"
                            color: root.searchTextColor
                            font.pixelSize: root.searchIconSize
                        }

                        TextField {
                            id: searchField

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            placeholderText: "Search for apps..."
                            placeholderTextColor: root.searchPlaceholderColor

                            color: root.searchTextColor
                            font.family: root.uiFont
                            font.pixelSize: root.fontSize

                            verticalAlignment: TextInput.AlignVCenter

                            background: Item {}

                            selectByMouse: true

                            Keys.priority: Keys.BeforeItem

                            onTextChanged: {
                                root.selectedIndex =
                                    text.trim().length > 0 ? 0 : -1

                                root.powerMenu = false

                                if (appList.count > 0)
                                    appList.positionViewAtBeginning()
                            }

                            Keys.onPressed: event =>
                                root.handleKey(event)
                        }

                        Glyph {
                            visible: searchField.text.length > 0

                            text: "󰅖"
                            color: root.searchPlaceholderColor
                            font.pixelSize: root.searchIconSize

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

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    Flickable {
                        id: homeScroll

                        anchors.fill: parent
                        visible: root.homePage

                        contentWidth: width
                        contentHeight: homeContent.implicitHeight

                        boundsBehavior: Flickable.StopAtBounds

                        function ensureVisible() {
                            const i = root.selectedIndex
                            let item = null

                            if (i === 0)
                                item = pinnedHeader

                            else if (i >= root.pinnedStart &&
                                     i < root.moreIndex)
                                item = pinnedRepeater.itemAt(
                                    i - root.pinnedStart
                                )

                            else if (i === root.moreIndex)
                                item = recommendedHeader

                            else if (i >= root.recommendedStart &&
                                     i < root.powerIndex)
                                item = recommendedRepeater.itemAt(
                                    i - root.recommendedStart
                                )

                            if (!item)
                                return

                            const y = item.mapToItem(
                                homeContent, 0, 0
                            ).y

                            if (y < contentY)
                                contentY = y

                            if (y + item.height > contentY + height)
                                contentY = y + item.height - height

                            contentY = Math.max(
                                0,
                                Math.min(contentY, contentHeight - height)
                            )
                        }

                        Column {
                            id: homeContent

                            width: homeScroll.width
                            spacing: 12

                            // ================= PINNED =================

                            Header {
                                id: pinnedHeader

                                width: parent.width
                                height: 34
                                title: "Pinned"

                                Pill {
                                    label: "All apps  ›"
                                    current: root.selectedIndex === 0

                                    onActivated:
                                        root.resetPage(true, false)
                                }
                            }

                            GridLayout {
                                width: parent.width

                                columns: root.columns
                                columnSpacing: 6
                                rowSpacing: 6

                                Repeater {
                                    id: pinnedRepeater

                                    model: root.pinnedApps

                                    delegate: Rectangle {
                                        id: pin

                                        required property var modelData
                                        required property int index

                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 90
                                        Layout.preferredHeight:
                                            root.iconSize + 38

                                        radius: 16

                                        color: root.selectedIndex ===
                                               root.pinnedStart + index
                                            ? root.active
                                            : pinMouse.containsMouse
                                                ? root.hover
                                                : "transparent"

                                        scale: pinMouse.pressed ? 0.95 : 1

                                        Behavior on color {
                                            ColorAnimation {
                                                duration: 150
                                            }
                                        }

                                        Behavior on scale {
                                            NumberAnimation {
                                                duration: 120
                                            }
                                        }

                                        Column {
                                            anchors.centerIn: parent
                                            width: parent.width - 8
                                            spacing: 6

                                            AppIcon {
                                                anchors.horizontalCenter:
                                                    parent.horizontalCenter

                                                width: root.iconSize
                                                height: root.iconSize

                                                app: pin.modelData
                                            }

                                            Txt {
                                                width: parent.width
                                                text: pin.modelData.name
                                                font.pixelSize: 11

                                                horizontalAlignment:
                                                    Text.AlignHCenter
                                            }
                                        }

                                        MouseArea {
                                            id: pinMouse

                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor

                                            onClicked:
                                                root.launchApp(pin.modelData)
                                        }
                                    }
                                }
                            }

                            // ================= RECOMMENDED =================

                            Header {
                                id: recommendedHeader

                                width: parent.width
                                height: 34
                                title: "Recommended"

                                Pill {
                                    label: "More  ›"

                                    current:
                                        root.selectedIndex === root.moreIndex

                                    onActivated:
                                        root.resetPage(false, true)
                                }
                            }

                            GridLayout {
                                width: parent.width

                                columns: 2
                                columnSpacing: 10
                                rowSpacing: 6

                                Repeater {
                                    id: recommendedRepeater

                                    model: root.recommendedApps.slice(0, 6)

                                    delegate: AppRow {
                                        required property var modelData
                                        required property int index

                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 100
                                        Layout.preferredHeight: 50

                                        app: modelData

                                        description:
                                            root.getDescription(modelData)

                                        current:
                                            root.selectedIndex ===
                                            root.recommendedStart + index

                                        onActivated:
                                            root.launchApp(modelData)
                                    }
                                }
                            }
                        }
                    }

                    // ================= ALL APPS / SEARCH =================

                    ColumnLayout {
                        anchors.fill: parent
                        visible: !root.homePage
                        spacing: 10

                        Header {
                            Layout.fillWidth: true

                            title: searchField.text.trim().length > 0
                                ? "Search results"
                                : root.recommendedPage
                                    ? "Recommended"
                                    : "All apps"

                            Pill {
                                label: "‹ Back"

                                onActivated:
                                    root.resetPage(false, false)
                            }
                        }

                        Txt {
                            visible: root.listApps.length === 0

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            text: "No applications found"
                            color: root.muted

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        ListView {
                            id: appList

                            visible: root.listApps.length > 0

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            clip: true
                            spacing: 5

                            model: root.listApps
                            boundsBehavior: Flickable.StopAtBounds

                            delegate: AppRow {
                                required property var modelData
                                required property int index

                                width: appList.width
                                height: 54

                                app: modelData

                                description:
                                    root.getDescription(modelData)

                                current: root.selectedIndex === index

                                onActivated:
                                    root.launchApp(modelData)
                            }
                        }
                    }
                }

                // ================= FOOTER =================

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1

                    color: root.separatorColor
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    Layout.maximumHeight: 46

                    spacing: 12

                    Rectangle {
                        implicitWidth: 36
                        implicitHeight: 36
                        radius: 18

                        color: root.hover

                        Glyph {
                            anchors.centerIn: parent
                            text: "󰀄"
                            color: root.foreground
                        }
                    }

                    Txt {
                        text: "Raiyan"
                        font.pixelSize: root.fontSize
                        font.weight: Font.DemiBold
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        implicitWidth: 36
                        implicitHeight: 36
                        radius: 18

                        color: powerMouse.containsMouse ||
                               root.powerMenu ||
                               root.selectedIndex === root.powerIndex
                            ? root.active
                            : root.hover

                        Glyph {
                            anchors.centerIn: parent
                            text: "󰐥"
                            color: root.foreground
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

            // ================= POWER MENU =================

            Rectangle {
                visible: root.powerMenu
                z: 100

                width: 180
                height: powerColumn.implicitHeight + 16

                anchors {
                    right: parent.right
                    bottom: parent.bottom

                    rightMargin: root.padding
                    bottomMargin: root.padding + 50
                }

                radius: 16
                color: root.backgroundColor

                border.width: root.borderWidth
                border.color: root.borderColor

                Column {
                    id: powerColumn

                    x: 8
                    y: 8
                    width: parent.width - 16
                    spacing: 3

                    Repeater {
                        model: root.powerOptions

                        delegate: Rectangle {
                            id: powerItem

                            required property var modelData
                            required property int index

                            width: powerColumn.width
                            height: 36
                            radius: 10

                            color: root.powerSelected === index
                                ? root.active
                                : "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                spacing: 12

                                Glyph {
                                    text: powerItem.modelData.icon
                                    color: root.foreground
                                }

                                Txt {
                                    Layout.fillWidth: true
                                    text: powerItem.modelData.name
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor

                                onEntered:
                                    root.powerSelected = powerItem.index

                                onClicked:
                                    root.runCommand(powerItem.modelData.cmd)
                            }
                        }
                    }
                }
            }
        }
    }
}