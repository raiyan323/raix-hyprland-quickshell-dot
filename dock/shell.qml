//@ pragma IconTheme Raix-Icons

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    id: root

    // ================= THEME =================

    readonly property color glass: '#ed242424'
    readonly property color hover: "#303b4c"
    readonly property color activeColor: "#34445a"

    readonly property color foreground: "#e6edf7"
    readonly property color muted: "#9aa8bd"
    readonly property color indicator: "#a8c9ed"

    readonly property color borderColor: "#46546b"

    readonly property string uiFont: "Inter"
    readonly property string iconFont: "JetBrainsMono Nerd Font"

    readonly property int iconSize: 36
    readonly property int buttonSize: 50
    readonly property int dockHeight: 60

    // ================= PINNED APPS =================

   property var pinnedApps: [
    {
        name: "Firefox",
        icon: "firefox",
        ids: ["firefox", "org.mozilla.firefox"],
        cmd: ["firefox"]
    },
    {
        name: "Files",
        icon: "folder",
        ids: ["org.gnome.nautilus", "nautilus"],
        cmd: ["nautilus"]
    },
    {
        name: "WezTerm",
        icon: "org.wezfurlong.wezterm",
        ids: ["org.wezfurlong.wezterm", "wezterm"],
        cmd: ["wezterm"]
    },
    {
        name: "VS Code",
        icon: "vscode",
        ids: ["code", "visual-studio-code"],
        cmd: ["code"]
    },
    {
        name: "Zed",
        icon: "zed",
        ids: ["dev.zed.zed", "zed"],
        cmd: ["zed"]
    },
    {
        name: "Neovim",
        icon: "nvim",
        ids: ["nvim", "neovim"],
        cmd: ["wezterm", "start", "nvim"]
    },
    {
        name: "Kitty",
        icon: "kitty",
        ids: ["kitty", "net.kovidgoyal.kitty"],
        cmd: ["kitty"]
    },
    {
        name: "Bruno",
        icon: "bruno",
        ids: ["bruno", "com.usebruno.bruno"],
        cmd: ["bruno"]
    },
    {
        name: "Prism Launcher",
        icon: "org.prismlauncher.PrismLauncher",
        ids: ["org.prismlauncher.prismlauncher", "prismlauncher"],
        cmd: ["prismlauncher"]
    },
    {
        name: "Modrinth",
        icon: "com.modrinth.ModrinthApp",
        ids: ["com.modrinth.modrinthapp", "modrinth-app", "modrinth"],
        cmd: ["modrinth-app"]
    }
]

    // ================= WINDOW MATCHING =================

    function windowClass(win) {
        if (!win)
            return ""

        let appId = win.wayland
            ? win.wayland.appId : ""

        if (!appId && win.lastIpcObject)
            appId = win.lastIpcObject["class"]

        return (appId || "").toLowerCase()
    }

    function matchesApp(win, app) {
        let cls = windowClass(win)

        if (!cls)
            return false

        return app.ids.some(
            id => id.toLowerCase() === cls
        )
    }

    function windowsFor(app) {
        return Hyprland.toplevels.values.filter(
            win => matchesApp(win, app)
        )
    }

    function focusWindow(win) {
        if (!win)
            return

        let address = win.address

        if (!address)
            return

        if (!address.startsWith("0x"))
            address = "0x" + address

        Hyprland.dispatch(
            "focuswindow address:" + address
        )
    }

    function openOrFocus(app) {
        let windows = windowsFor(app)

        if (windows.length > 0) {
            let active = Hyprland.activeToplevel

            if (active && windows.length > 1) {
                let index = windows.findIndex(
                    win => win.address === active.address
                )

                if (index >= 0) {
                    focusWindow(
                        windows[(index + 1) % windows.length]
                    )
                    return
                }
            }

            focusWindow(windows[0])
            return
        }

        Quickshell.execDetached(app.cmd)
    }

    // ================= DYNAMIC APPS =================

    property var extraWindows: {
        let result = []
        let seen = {}

        for (let win of Hyprland.toplevels.values) {
            let cls = windowClass(win)

            if (!cls || seen[cls])
                continue

            let pinned = pinnedApps.some(
                app => matchesApp(win, app)
            )

            if (!pinned) {
                result.push({
                    appId: cls,
                    title: win.title || cls,
                    window: win
                })

                seen[cls] = true
            }
        }

        return result
    }

    function openLauncher() {
        Quickshell.execDetached([
            "qs", "-c", "raix",
            "ipc", "call", "raix", "toggle"
        ])
    }

    // ================= DOCK WINDOW =================

    PanelWindow {
        id: dock

        anchors {
            bottom: true
        }

        implicitWidth: dockRow.implicitWidth + 28
        implicitHeight: root.dockHeight

        margins.bottom: 10

        color: "transparent"

        exclusionMode: ExclusionMode.Auto

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        // ================= GLASS BACKGROUND =================

        Rectangle {
            id: dockBackground

            anchors.fill: parent

            radius: 13
            color: root.glass

            border.width: 0
            border.color: root.borderColor

            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "#f0232c3c"
                }

                GradientStop {
                    position: 1
                    color: "#f0121722"
                }
            }

            RowLayout {
                id: dockRow

                anchors.centerIn: parent
                spacing: 5

                // ================= START BUTTON =================

                Item {
                    Layout.preferredWidth: root.buttonSize
                    Layout.preferredHeight: 54

                    Rectangle {
                        anchors.fill: parent
                        radius: 13

                        color: startMouse.containsMouse
                            ? root.hover : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }
                    }

                    Text {
                        anchors.centerIn: parent

                        text: "󰀻"
                        color: root.foreground

                        font.family: root.iconFont
                        font.pixelSize: 30

                        scale: startMouse.containsMouse
                            ? 1.12 : 1

                        Behavior on scale {
                            NumberAnimation {
                                duration: 160
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    MouseArea {
                        id: startMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: root.openLauncher()
                    }
                }

                // ================= SEPARATOR =================

                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 30

                    Layout.leftMargin: 3
                    Layout.rightMargin: 3

                    color: "#465064"
                }

                // ================= PINNED APPS =================

                Repeater {
                    model: root.pinnedApps

                    delegate: Item {
                        id: appItem

                        required property var modelData

                        property var runningWindows:
                            root.windowsFor(modelData)

                        property bool isRunning:
                            runningWindows.length > 0

                        property bool isActive:
                            isRunning &&
                            runningWindows.some(
                                win => win.activated
                            )

                        Layout.preferredWidth: root.buttonSize
                        Layout.preferredHeight: 54

                        // Hover background

                        Rectangle {
                            anchors.fill: parent
                            radius: 13

                            color: appMouse.containsMouse
                                ? root.hover
                                : "transparent"

                            Behavior on color {
                                ColorAnimation {
                                    duration: 150
                                }
                            }
                        }

                        // App icon

                        Image {
                            id: appIcon

                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -2

                            width: root.iconSize
                            height: root.iconSize

                            source: Quickshell.iconPath(
                                appItem.modelData.icon
                            )

                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            smooth: true

                            scale: appMouse.containsMouse
                                ? 1.15 : 1.0

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 180
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        // Running indicator

                        Rectangle {
                            visible: appItem.isRunning

                            anchors.horizontalCenter:
                                parent.horizontalCenter

                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 2

                            width: appItem.isActive ? 19 : 6
                            height: 4
                            radius: 2

                            color: root.indicator

                            Behavior on width {
                                NumberAnimation {
                                    duration: 150
                                }
                            }
                        }

                        MouseArea {
                            id: appMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                root.openOrFocus(
                                    appItem.modelData
                                )
                            }
                        }
                    }
                }

                // ================= OTHER RUNNING APPS =================

                Rectangle {
                    visible: root.extraWindows.length > 0

                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 30

                    color: "#465064"
                }

                Repeater {
                    model: root.extraWindows

                    delegate: Item {
                        id: extraApp

                        required property var modelData

                        Layout.preferredWidth: root.buttonSize
                        Layout.preferredHeight: 54

                        Rectangle {
                            anchors.fill: parent
                            radius: 13

                            color: extraMouse.containsMouse
                                ? root.hover
                                : "transparent"
                        }

                        Image {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -2

                            width: root.iconSize
                            height: root.iconSize

                            source: Quickshell.iconPath(
                                extraApp.modelData.appId,
                                "application-x-executable"
                            )

                            fillMode: Image.PreserveAspectFit
                            asynchronous: true

                            scale: extraMouse.containsMouse
                                ? 1.15 : 1

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 180
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        Rectangle {
                            anchors.horizontalCenter:
                                parent.horizontalCenter

                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 2

                            width: 8
                            height: 4
                            radius: 2

                            color: root.indicator
                        }

                        MouseArea {
                            id: extraMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                root.focusWindow(
                                    extraApp.modelData.window
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}