//@ pragma IconTheme Raix-Icons

import QtQuick
import Quickshell
import Quickshell.Wayland

Item {
    id: root

    property color foreground: "#ffffff"

    property int iconSize: 22
    property int itemWidth: 34
    property int itemHeight: 30

    property var apps: []

    implicitWidth: appRow.implicitWidth
    implicitHeight: itemHeight

    // ================= ICON LOOKUP =================

    function getIcon(appId) {
        if (!appId)
            return Quickshell.iconPath(
                "application-x-executable"
            )

        const aliases = {
            "code": "code",
            "code-oss": "code",
            "visual-studio-code": "code",

            "firefox": "firefox",

            "org.gnome.nautilus": "org.gnome.Nautilus",
            "nautilus": "org.gnome.Nautilus",

            "wezterm": "org.wezfurlong.wezterm",
            "org.wezfurlong.wezterm": "org.wezfurlong.wezterm",

            "zed": "zed",
            "dev.zed.zed": "zed",

            "blender": "blender",
            "discord": "discord",
            "spotify": "spotify",
            "steam": "steam",

            "org.kde.dolphin": "org.kde.dolphin",
            "raix-note": "raix-note",
            "raix-files": "raix-files"
        }

        const key = appId.toLowerCase()
        const customIcon = aliases[key] || appId

        // Prefer the custom icon theme
        const customPath = Quickshell.iconPath(customIcon)

        if (customPath && customPath.length > 0)
            return customPath

        // Fall back to desktop entry
        const entry = DesktopEntries.heuristicLookup(appId)

        if (entry && entry.icon)
            return Quickshell.iconPath(
                entry.icon,
                "application-x-executable"
            )

        return Quickshell.iconPath(
            "application-x-executable"
        )
    }

    // ================= GROUP WINDOWS =================

    function rebuildApps() {
        const windows = ToplevelManager.toplevels.values
        let result = []
        let indexes = {}

        for (let i = 0; i < windows.length; i++) {
            const win = windows[i]

            if (!win || win.parent)
                continue

            const appId = win.appId || "application-x-executable"
            const key = appId.toLowerCase()

            if (indexes[key] === undefined) {
                indexes[key] = result.length

                result.push({
                    appId: appId,
                    title: win.title || appId,
                    window: win,
                    count: 1,
                    active: win.activated
                })
            } else {
                const app = result[indexes[key]]
                app.count++

                if (win.activated) {
                    app.active = true
                    app.window = win
                    app.title = win.title || appId
                }
            }
        }

        root.apps = result
    }

    // ================= WINDOW EVENTS =================

    Connections {
        target: ToplevelManager.toplevels

        function onValuesChanged() {
            root.rebuildApps()
        }
    }

    Connections {
        target: ToplevelManager

        function onActiveToplevelChanged() {
            root.rebuildApps()
        }
    }

    Component.onCompleted: rebuildApps()

    // ================= TASKBAR =================

    Row {
        id: appRow

        spacing: 4
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: root.apps

            delegate: Item {
                id: appItem

                required property var modelData

                width: root.itemWidth
                height: root.itemHeight

                // ================= BACKGROUND =================

                Rectangle {
                    anchors.fill: parent
                    radius: 8

                    color: mouseArea.containsMouse
                        ? "#35ffffff"
                        : appItem.modelData.active
                            ? "#20ffffff"
                            : "transparent"

                    Behavior on color {
                        ColorAnimation {
                            duration: 150
                        }
                    }
                }

                // ================= APP ICON =================

                Image {
                    width: root.iconSize
                    height: root.iconSize

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 2

                    source: root.getIcon(
                        appItem.modelData.appId
                    )

                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    asynchronous: true

                    opacity: appItem.modelData.active ? 1 : 0.8
                }

                // ================= INDICATOR =================

                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottomMargin: 1

                    width: appItem.modelData.active ? 18 : 6
                    height: 3
                    radius: 3

                    color: appItem.modelData.active
                        ? root.foreground
                        : "#888888"

                    Behavior on width {
                        NumberAnimation {
                            duration: 180
                        }
                    }
                }

                // ================= WINDOW COUNT =================

                Rectangle {
                    visible: appItem.modelData.count > 1

                    anchors.top: parent.top
                    anchors.right: parent.right

                    width: 14
                    height: 14
                    radius: 7

                    color: "#35383e"
                    border.color: "#777777"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent

                        text: appItem.modelData.count
                        color: "white"

                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 9
                        font.bold: true
                    }
                }

                // ================= CLICK TO FOCUS =================

                MouseArea {
                    id: mouseArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        const win = appItem.modelData.window

                        if (win)
                            win.activate()
                    }
                }
            }
        }
    }
}
