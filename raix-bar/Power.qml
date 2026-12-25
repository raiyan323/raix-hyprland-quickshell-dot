
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    width: 24
    height: 28

    property bool opened: false
    property string pendingAction: ""

    readonly property string iconFont: "JetBrainsMono Nerd Font"

    // ================= SETTINGS =================

    property string configPath:
        Quickshell.env("HOME") +
        "/.config/quickshell/raix-settings/system.json"

    property var defaults: ({
        popupBackground: "#171b22",
        popupOpacity: 0.92,
        popupSurface: "#222a34",
        popupHover: "#303b49",
        popupBorderColor: "#454d59",
        popupForeground: "#e4e8ef",
        popupMuted: "#aab2be",
        popupAccent: "#aabccc",
        popupRadius: 22,
        popupBorderWidth: 1,
        popupWidth: 360,
        popupButtonRadius: 14,
        popupButtonHeight: 62,
        popupFontFamily: "Inter",
        popupFontSize: 13,
        popupIconSize: 22
    })

    property var settings: defaults

    function loadSettings() {
        try {
            var parsed = JSON.parse(settingsFile.text())
            settings = Object.assign({}, defaults, parsed)
        } catch (error) {
            settings = defaults
        }
    }

    FileView {
        id: settingsFile

        path: root.configPath
        watchChanges: true

        onLoaded: root.loadSettings()
        onFileChanged: reload()
    }

    // ================= THEME =================

    readonly property color background: {
        var c = Qt.color(
            settings.popupBackground || defaults.popupBackground
        )

        var opacity = Math.max(
            0,
            Math.min(
                1,
                Number(settings.popupOpacity ?? defaults.popupOpacity)
            )
        )

        return Qt.rgba(c.r, c.g, c.b, c.a * opacity)
    }

    readonly property color surface:
        settings.popupSurface || defaults.popupSurface

    readonly property color hoverColor:
        settings.popupHover || defaults.popupHover

    readonly property color borderColor:
        settings.popupBorderColor || defaults.popupBorderColor

    readonly property color foreground:
        settings.popupForeground || defaults.popupForeground

    readonly property color muted:
        settings.popupMuted || defaults.popupMuted

    readonly property color accent:
        settings.popupAccent || defaults.popupAccent

    readonly property color danger: "#ed8796"

    readonly property int popupRadius:
        Math.max(0, Number(settings.popupRadius ?? defaults.popupRadius))

    readonly property int popupWidth:
        Math.max(
            260,
            Math.min(
                600,
                Number(settings.popupWidth ?? defaults.popupWidth)
            )
        )

    readonly property int popupFontSize:
        Math.max(8, Number(settings.popupFontSize ?? defaults.popupFontSize))

    readonly property int popupIconSize:
        Math.max(12, Number(settings.popupIconSize ?? defaults.popupIconSize))

    readonly property int popupBorderWidth:
        Math.max(0, Number(settings.popupBorderWidth ?? defaults.popupBorderWidth))

    readonly property int buttonRadius:
        Math.max(0, Number(settings.popupButtonRadius ?? defaults.popupButtonRadius))

    readonly property int buttonHeight:
        Math.max(30, Number(settings.popupButtonHeight ?? defaults.popupButtonHeight))

    readonly property string textFont:
        settings.popupFontFamily || "Inter"

    // ================= FUNCTIONS =================

    function executeAction(action) {
        opened = false
        pendingAction = ""

        switch (action) {
        case "Lock":
            Quickshell.execDetached([
                "qs",
                "-c",
                "raix-lock"
            ])
            break

        case "Logout":
            Quickshell.execDetached([
                "hyprctl",
                "dispatch",
                "exit"
            ])
            break

        case "Restart":
            Quickshell.execDetached([
                "systemctl",
                "reboot"
            ])
            break

        case "Shutdown":
            Quickshell.execDetached([
                "systemctl",
                "poweroff"
            ])
            break
        }
    }

    function actionIcon(action) {
        switch (action) {
        case "Lock": return "󰌾"
        case "Logout": return "󰍃"
        case "Restart": return "󰜉"
        case "Shutdown": return "󰐥"
        default: return "󰋗"
        }
    }

    function cancelAction() {
        pendingAction = ""
    }

    function closePopup() {
        opened = false
        pendingAction = ""
    }

    // ================= BAR BUTTON =================

    Rectangle {
        anchors.fill: parent
        radius: 14

        color: powerMouse.containsMouse || root.opened
            ? "#40FFFFFF"
            : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 180
            }
        }

        Text {
            anchors.centerIn: parent

            text: "󰐥"

            color: root.opened
                ? root.accent
                : "#ffffff"

            font.family: root.iconFont
            font.pixelSize: 20
        }

        MouseArea {
            id: powerMouse

            anchors.fill: parent
            hoverEnabled: true

            cursorShape: Qt.PointingHandCursor

            onClicked: {
                if (root.opened) {
                    root.closePopup()
                } else {
                    root.pendingAction = ""
                    root.opened = true
                }
            }
        }
    }

    // ================= POWER POPUP =================

    PopupWindow {
        id: popup

        visible: root.opened

        anchor.item: root
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left

        // Outside click automatically dismisses this popup.
        grabFocus: true

        implicitWidth: root.popupWidth

        implicitHeight:
            root.pendingAction === "" ? 260 : 190

        color: "transparent"

        onVisibleChanged: {
            if (!visible) {
                root.opened = false
                root.pendingAction = ""
            }
        }

        Rectangle {
            anchors.fill: parent

            radius: root.popupRadius
            color: root.background

            border.width: root.popupBorderWidth
            border.color: root.borderColor

            antialiasing: true

            // ================= MAIN MENU =================

            Column {
                anchors.fill: parent
                anchors.margins: 16

                spacing: 12

                visible: root.pendingAction === ""

                Row {
                    spacing: 10

                    Text {
                        text: "󰐥"
                        color: root.accent

                        font.family: root.iconFont
                        font.pixelSize: root.popupIconSize

                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Power Menu"
                        color: root.foreground

                        font.family: root.textFont
                        font.pixelSize: root.popupFontSize + 4
                        font.bold: true

                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: root.borderColor
                }

                Grid {
                    width: parent.width
                    columns: 2
                    spacing: 10

                    Repeater {
                        model: [
                            "Lock",
                            "Logout",
                            "Restart",
                            "Shutdown"
                        ]

                        delegate: Rectangle {
                            id: actionCard

                            required property string modelData

                            width: (parent.width - 10) / 2
                            height: 78
                            radius: root.buttonRadius

                            color: cardMouse.containsMouse
                                ? root.hoverColor
                                : root.surface

                            border.width: root.popupBorderWidth

                            border.color: cardMouse.containsMouse
                                ? root.accent
                                : root.borderColor

                            Behavior on color {
                                ColorAnimation {
                                    duration: 180
                                }
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: 5

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter

                                    text: root.actionIcon(
                                        actionCard.modelData
                                    )

                                    color: actionCard.modelData === "Shutdown"
                                        ? root.danger
                                        : root.accent

                                    font.family: root.iconFont
                                    font.pixelSize: root.popupIconSize + 3
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter

                                    text: actionCard.modelData
                                    color: root.foreground

                                    font.family: root.textFont
                                    font.pixelSize: root.popupFontSize
                                }
                            }

                            MouseArea {
                                id: cardMouse

                                anchors.fill: parent
                                hoverEnabled: true

                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (actionCard.modelData === "Lock") {
                                        root.executeAction("Lock")
                                    } else {
                                        root.pendingAction =
                                            actionCard.modelData
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ================= CONFIRMATION =================

            Column {
                anchors.fill: parent
                anchors.margins: 18

                spacing: 12

                visible: root.pendingAction !== ""

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter

                    text: root.actionIcon(root.pendingAction)
                    color: root.danger

                    font.family: root.iconFont
                    font.pixelSize: root.popupIconSize + 6
                }

                Text {
                    width: parent.width

                    text: root.pendingAction + "?"
                    color: root.foreground

                    horizontalAlignment: Text.AlignHCenter

                    font.family: root.textFont
                    font.pixelSize: root.popupFontSize + 4
                    font.bold: true
                }

                Text {
                    width: parent.width

                    text: "Are you sure you want to continue?"
                    color: root.muted

                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap

                    font.family: root.textFont
                    font.pixelSize: root.popupFontSize - 2
                }

                Row {
                    width: parent.width
                    spacing: 8

                    Repeater {
                        model: ["Cancel", "Confirm"]

                        delegate: Rectangle {
                            id: confirmButton

                            required property string modelData

                            width: (parent.width - 8) / 2
                            height: root.buttonHeight
                            radius: root.buttonRadius

                            color: confirmMouse.containsMouse
                                ? root.hoverColor
                                : modelData === "Confirm"
                                    ? "#653d4a"
                                    : root.surface

                            border.width: root.popupBorderWidth
                            border.color: root.borderColor

                            Text {
                                anchors.centerIn: parent

                                text: confirmButton.modelData
                                color: root.foreground

                                font.family: root.textFont
                                font.pixelSize: root.popupFontSize - 1
                            }

                            MouseArea {
                                id: confirmMouse

                                anchors.fill: parent
                                hoverEnabled: true

                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (confirmButton.modelData === "Cancel") {
                                        root.cancelAction()
                                    } else {
                                        root.executeAction(
                                            root.pendingAction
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
}
