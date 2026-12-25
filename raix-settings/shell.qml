//@ pragma IconTheme Raix-Icons

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    property int currentPage: 0
    readonly property string dir: Quickshell.env("HOME") + "/.config/quickshell/raix-settings/"

    // ===== THEME =====
    readonly property color foreground: "#e8ecf4"
    readonly property color muted: "#8b95a7"
    readonly property color accent: "#a5b8e8"
    readonly property color surface: "#202530"
    readonly property color line: "#2a303b"

    readonly property var pages: [
        { title: "Bar", icon: "󰍜", sub: "Customize your desktop panel" },
        { title: "Launcher", icon: "󰀻", sub: "Customize your application launcher" },
        { title: "System", icon: "󰒓", sub: "Customize system popup appearance" },
        { title: "Clipboard", icon: "󰅇", sub: "Customize your clipboard popup" }
    ]

    // ===== BAR =====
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
    property alias loaded: barStore.ready

    // ===== LAUNCHER =====
    property color backgroundColor: "#171b22"
    property real backgroundOpacity: 0.92
    property color launcherForeground: "#e4e8ef"
    property color launcherMuted: "#aab2be"
    property color launcherBorderColor: "#454d59"
    property color accentColor: "#aabccc"
    property int launcherBorderWidth: 1
    property string uiFont: "JetBrainsMono Nerd Font"
    property int launcherFontSize: 14
    property int launcherWidth: 680
    property int launcherHeight: 610
    property int bottomMargin: 55
    property int cornerRadius: 26
    property int iconSize: 42
    property int columns: 6
    property int maxPinned: 12
    property int padding: 22
    property int spacing: 14
    property alias launcherLoaded: launcherStore.ready

    // ===== SYSTEM =====
    property color popupBackground: "#171b22"
    property real popupOpacity: 0.92
    property color popupSurface: "#222a34"
    property color popupHover: "#303b49"
    property color popupBorderColor: "#454d59"
    property color popupForeground: "#e4e8ef"
    property color popupMuted: "#aab2be"
    property color popupAccent: "#aabccc"
    property int popupRadius: 22
    property int popupBorderWidth: 1
    property int popupWidth: 360
    property int popupButtonRadius: 14
    property int popupButtonHeight: 62
    property string popupFontFamily: "Inter"
    property int popupFontSize: 13
    property int popupIconSize: 22
    property alias systemLoaded: systemStore.ready

    // ===== LOAD / SAVE =====
    function apply(defs, map, data) {
        for (const key in defs)
            root[map[key] ?? key] = data[key] ?? defs[key]
    }

    function dump(defs, map) {
        const out = {}
        for (const key in defs) {
            const value = root[map[key] ?? key]
            out[key] = typeof value === "object" ? value.toString() : value
        }
        return out
    }

    function saveConfig() { barStore.save() }
    function resetConfig() { barStore.reset() }
    function saveLauncherConfig() { launcherStore.save() }
    function resetLauncherConfig() { launcherStore.reset() }
    function saveSystemConfig() { systemStore.save() }
    function resetSystemConfig() { systemStore.reset() }

    component Store: FileView {
        id: store
        property var defs: ({})
        property var map: ({})
        property bool ready: false

        watchChanges: true
        onFileChanged: reload()

        function save() {
            if (ready)
                setText(JSON.stringify(root.dump(defs, map), null, 2))
        }

        function reset() {
            root.apply(defs, map, {})
            save()
        }

        onLoaded: {
            try {
                root.apply(defs, map, JSON.parse(text()))
            } catch (e) {
                console.warn("Settings:", path, e)
            }
            ready = true
        }

        onLoadFailed: {
            if (!ready) {
                ready = true
                save()
            }
        }
    }

    Store {
        id: barStore
        path: root.dir + "bar.json"
        defs: ({
            barColor: "#171b22", barOpacity: 0.85, fontColor: "#e4e8ef", fontSize: 14,
            fontFamily: "JetBrainsMono Nerd Font", barRadius: 18, barHeight: 36,
            topMargin: 2, sideMargin: 14, borderColor: "#454d59", borderWidth: 1
        })
    }

    Store {
        id: launcherStore
        path: root.dir + "launcher.json"
        map: ({
            foreground: "launcherForeground", muted: "launcherMuted",
            borderColor: "launcherBorderColor", borderWidth: "launcherBorderWidth",
            fontSize: "launcherFontSize"
        })
        defs: ({
            backgroundColor: "#171b22", backgroundOpacity: 0.92, foreground: "#e4e8ef",
            muted: "#aab2be", borderColor: "#454d59", borderWidth: 1, accentColor: "#aabccc",
            uiFont: "JetBrainsMono Nerd Font", fontSize: 14, launcherWidth: 680,
            launcherHeight: 610, bottomMargin: 55, cornerRadius: 26, iconSize: 42,
            columns: 6, maxPinned: 12, padding: 22, spacing: 14
        })
    }

    Store {
        id: systemStore
        path: root.dir + "system.json"
        defs: ({
            popupBackground: "#171b22", popupOpacity: 0.92, popupSurface: "#222a34",
            popupHover: "#303b49", popupBorderColor: "#454d59", popupForeground: "#e4e8ef",
            popupMuted: "#aab2be", popupAccent: "#aabccc", popupRadius: 22,
            popupBorderWidth: 1, popupWidth: 360, popupButtonRadius: 14,
            popupButtonHeight: 62, popupFontFamily: "Inter", popupFontSize: 13,
            popupIconSize: 22
        })
    }

    // Remembers the sidebar layout
    FileView {
        path: root.dir + "ui.json"
        blockLoading: true
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: ui
            property int sidebarWidth: 230
            property bool sidebarOpen: true
        }
    }

    // ===== WINDOW =====
    PanelWindow {
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "raix-settings"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Shortcut { sequence: "Escape"; onActivated: Qt.quit() }
        Shortcut { sequence: "Ctrl+B"; onActivated: ui.sidebarOpen = !ui.sidebarOpen }
        Shortcut { sequence: "Ctrl+1"; onActivated: root.currentPage = 0 }
        Shortcut { sequence: "Ctrl+2"; onActivated: root.currentPage = 1 }
        Shortcut { sequence: "Ctrl+3"; onActivated: root.currentPage = 2 }
        Shortcut { sequence: "Ctrl+4"; onActivated: root.currentPage = 3 }

        Rectangle {
            anchors.fill: parent
            color: "#99080a0f"
            MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
        }

        Rectangle {
            id: panel
            anchors.centerIn: parent
            width: Math.min(1040, parent.width - 48)
            height: Math.min(720, parent.height - 48)
            radius: 18
            color: "#161920"
            border.width: 1
            border.color: root.line

            MouseArea { anchors.fill: parent }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 1
                spacing: 0

                // ===== ACTIVITY BAR =====
                Rectangle {
                    Layout.preferredWidth: 58
                    Layout.fillHeight: true
                    color: "#111318"
                    topLeftRadius: 17
                    bottomLeftRadius: 17

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.topMargin: 12
                        anchors.bottomMargin: 12
                        spacing: 6

                        Repeater {
                            model: root.pages

                            Rectangle {
                                id: activity
                                required property var modelData
                                required property int index
                                readonly property bool selected: root.currentPage === index

                                Layout.alignment: Qt.AlignHCenter
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 42
                                radius: 12
                                color: selected ? "#252c3a" : activityMouse.containsMouse ? "#1d212a" : "transparent"
                                Behavior on color { ColorAnimation { duration: 140 } }

                                Text {
                                    anchors.centerIn: parent
                                    text: activity.modelData.icon
                                    color: activity.selected ? root.accent : root.muted
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 20
                                }

                                MouseArea {
                                    id: activityMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (activity.selected) {
                                            ui.sidebarOpen = !ui.sidebarOpen
                                        } else {
                                            root.currentPage = activity.index
                                        }
                                    }
                                }

                                ToolTip.visible: activityMouse.containsMouse && !ui.sidebarOpen
                                ToolTip.text: modelData.title
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // ===== SIDE PANEL =====
                Rectangle {
                    id: side
                    property real dragWidth: ui.sidebarWidth

                    Layout.preferredWidth: ui.sidebarOpen ? dragWidth : 0
                    Layout.fillHeight: true
                    color: "#1a1e26"
                    clip: true

                    Behavior on Layout.preferredWidth {
                        enabled: !splitter.pressed
                        NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                    }

                    ColumnLayout {
                        width: side.dragWidth - 28
                        height: parent.height - 28
                        x: 14
                        y: 14
                        spacing: 6

                        Text {
                            text: "SETTINGS"
                            color: root.muted
                            font.family: "Inter"
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            font.letterSpacing: 1.5
                            Layout.bottomMargin: 8
                        }

                        TextField {
                            id: filter
                            Layout.fillWidth: true
                            Layout.preferredHeight: 36
                            Layout.bottomMargin: 8
                            placeholderText: "Search settings..."
                            placeholderTextColor: root.muted
                            color: root.foreground
                            font.pixelSize: 12
                            leftPadding: 12
                            background: Rectangle {
                                radius: 9
                                color: "#12151b"
                                border.width: 1
                                border.color: filter.activeFocus ? root.accent : root.line
                            }
                        }

                        Repeater {
                            model: root.pages

                            Rectangle {
                                id: entry
                                required property var modelData
                                required property int index
                                readonly property bool selected: root.currentPage === index

                                visible: modelData.title.toLowerCase().includes(filter.text.toLowerCase())
                                Layout.fillWidth: true
                                Layout.preferredHeight: 38
                                radius: 9
                                color: selected ? "#2a3242" : entryMouse.containsMouse ? "#222732" : "transparent"
                                Behavior on color { ColorAnimation { duration: 140 } }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: 14
                                    text: entry.modelData.title
                                    color: entry.selected ? root.foreground : root.muted
                                    font.family: "Inter"
                                    font.pixelSize: 13
                                    font.weight: entry.selected ? Font.DemiBold : Font.Normal
                                }

                                MouseArea {
                                    id: entryMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.currentPage = entry.index
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        Text {
                            text: "Ctrl+B  toggle sidebar"
                            color: "#626c7d"
                            font.pixelSize: 11
                        }
                    }
                }

                // ===== SPLITTER =====
                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.fillHeight: true
                    color: splitter.containsMouse || splitter.pressed ? root.accent : root.line
                    z: 5

                    MouseArea {
                        id: splitter
                        anchors.fill: parent
                        anchors.leftMargin: -4
                        anchors.rightMargin: -4
                        hoverEnabled: true
                        preventStealing: true
                        cursorShape: Qt.SplitHCursor

                        onPositionChanged: mouse => {
                            if (!pressed)
                                return
                            const x = mapToItem(panel, mouse.x, 0).x - 59
                            ui.sidebarOpen = x > 130
                            if (ui.sidebarOpen)
                                side.dragWidth = Math.max(180, Math.min(340, x))
                        }
                        onReleased: ui.sidebarWidth = Math.round(side.dragWidth)
                    }
                }

                // ===== CONTENT =====
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 28
                    spacing: 18

                    RowLayout {
                        Layout.fillWidth: true

                        ColumnLayout {
                            spacing: 4
                            Text {
                                text: root.pages[root.currentPage].title
                                color: root.foreground
                                font.family: "Inter"
                                font.pixelSize: 24
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: root.pages[root.currentPage].sub
                                color: root.muted
                                font.family: "Inter"
                                font.pixelSize: 12
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Button {
                            id: resetButton
                            visible: root.currentPage < 3
                            text: "Reset"
                            implicitWidth: 82
                            implicitHeight: 34
                            onClicked: [barStore, launcherStore, systemStore][root.currentPage].reset()

                            contentItem: Text {
                                text: resetButton.text
                                color: root.foreground
                                font.pixelSize: 12
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: 9
                                color: resetButton.hovered ? "#2d3545" : root.surface
                                border.width: 1
                                border.color: root.line
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: root.line
                    }

                    Item {
                        id: content
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        NumberAnimation {
                            id: fade
                            target: content
                            property: "opacity"
                            from: 0
                            to: 1
                            duration: 200
                        }

                        Connections {
                            target: root
                            function onCurrentPageChanged() { fade.restart() }
                        }

                        BarSettings { anchors.fill: parent; config: root; visible: root.currentPage === 0 }
                        LauncherSettings { anchors.fill: parent; config: root; visible: root.currentPage === 1 }
                        SystemSettings { anchors.fill: parent; config: root; visible: root.currentPage === 2 }
                        ClipboardSettings { anchors.fill: parent; visible: root.currentPage === 3 }
                    }
                }
            }
        }
    }
}