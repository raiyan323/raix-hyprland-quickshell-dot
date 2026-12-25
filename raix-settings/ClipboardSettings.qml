import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root

    readonly property color fg: "#e4e8ef"
    readonly property color muted: "#969da8"
    readonly property color surface: "#20242b"
    readonly property color line: "#363c46"
    readonly property color accent: "#aabccc"

    readonly property var defaults: ({
        background: "#F0181C27", surface: "#252B39", hover: "#343E50",
        borderColor: "#414A5D", foreground: "#E8ECF4", muted: "#929DB1",
        accent: "#A5B8E8", danger: "#EF8792",
        opacity: 0.94, width: 460, height: 540, radius: 24, borderWidth: 1,
        buttonRadius: 13, itemRadius: 14,
        fontFamily: "Inter", fontSize: 14, titleSize: 21, iconSize: 22,
        autoClose: true, autoFocus: true, refreshAfterAction: true
    })

    property var config: Object.assign({}, defaults)
    property bool loaded: false

    function update(key, value) {
        if (!loaded)
            return
        const next = Object.assign({}, config)
        next[key] = value
        config = next
        saveTimer.restart()
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/quickshell/raix-settings/clipboard.json"

        onLoaded: {
            try {
                root.config = Object.assign({}, root.defaults, JSON.parse(text()))
            } catch (e) {
                console.warn("Clipboard settings:", e)
            }
            root.loaded = true
        }

        onLoadFailed: {
            root.loaded = true
            saveTimer.restart()
        }
    }

    Timer {
        id: saveTimer
        interval: 250
        onTriggered: file.setText(JSON.stringify(root.config, null, 2))
    }

    ScrollView {
        id: scroll
        anchors.fill: parent
        clip: true
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: scroll.availableWidth
            spacing: 10

            SectionTitle { text: "COLORS" }

            Repeater {
                model: [
                    ["background", "Background"], ["surface", "Surface"],
                    ["hover", "Hover"], ["borderColor", "Border"],
                    ["foreground", "Text"], ["muted", "Muted text"],
                    ["accent", "Accent"], ["danger", "Danger"]
                ]

                ColorSetting {
                    required property var modelData
                    title: modelData[1]
                    current: root.config[modelData[0]]
                    onPicked: value => root.update(modelData[0], value)
                }
            }

            SectionTitle { text: "APPEARANCE" }
            NumberSetting { title: "Opacity"; key: "opacity"; minimum: 0.1; maximum: 1; step: 0.01; percent: true }
            NumberSetting { title: "Popup width"; key: "width"; minimum: 250; maximum: 1000; step: 10 }
            NumberSetting { title: "Popup height"; key: "height"; minimum: 250; maximum: 1000; step: 10 }
            NumberSetting { title: "Popup radius"; key: "radius"; maximum: 50 }
            NumberSetting { title: "Border width"; key: "borderWidth"; maximum: 8 }
            NumberSetting { title: "Button radius"; key: "buttonRadius"; maximum: 40 }
            NumberSetting { title: "Item radius"; key: "itemRadius"; maximum: 40 }

            SectionTitle { text: "TYPOGRAPHY" }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                radius: 10
                color: root.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12

                    Text {
                        Layout.fillWidth: true
                        text: "Font family"
                        color: root.fg
                        font.pixelSize: 14
                    }

                    ComboBox {
                        Layout.preferredWidth: 200
                        model: ["Inter", "JetBrainsMono Nerd Font", "Noto Sans",
                                "FiraCode Nerd Font", "Iosevka", "Monospace"]
                        currentIndex: Math.max(0, model.indexOf(root.config.fontFamily))
                        onActivated: index => root.update("fontFamily", model[index])
                    }
                }
            }

            NumberSetting { title: "Font size"; key: "fontSize"; minimum: 8; maximum: 32 }
            NumberSetting { title: "Title size"; key: "titleSize"; minimum: 12; maximum: 48 }
            NumberSetting { title: "Icon size"; key: "iconSize"; minimum: 12; maximum: 48 }

            SectionTitle { text: "BEHAVIOR" }
            ToggleSetting { title: "Close after copying"; key: "autoClose" }
            ToggleSetting { title: "Focus search on open"; key: "autoFocus" }
            ToggleSetting { title: "Refresh after action"; key: "refreshAfterAction" }

            Button {
                Layout.fillWidth: true
                Layout.preferredHeight: 38
                Layout.topMargin: 8
                text: "Reset to defaults"
                onClicked: {
                    root.config = Object.assign({}, root.defaults)
                    saveTimer.restart()
                }
            }
        }
    }

    component SectionTitle: Text {
        Layout.topMargin: 10
        Layout.leftMargin: 3
        color: root.muted
        font.pixelSize: 11
        font.weight: Font.DemiBold
        font.letterSpacing: 1.3
    }

    component NumberSetting: Rectangle {
        id: ns
        property string title
        property string key
        property real minimum: 0
        property real maximum: 100
        property real step: 1
        property bool percent: false

        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: 10
        color: root.surface

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12

            Text {
                Layout.fillWidth: true
                text: ns.title
                color: root.fg
                font.pixelSize: 14
            }

            Slider {
                id: slider
                Layout.preferredWidth: 160
                from: ns.minimum
                to: ns.maximum
                stepSize: ns.step
                value: root.config[ns.key]
                onMoved: root.update(ns.key, Number(value.toFixed(2)))
            }

            Text {
                Layout.preferredWidth: 52
                horizontalAlignment: Text.AlignRight
                text: ns.percent ? Math.round(slider.value * 100) + "%"
                                 : Math.round(slider.value) + " px"
                color: root.accent
                font.pixelSize: 12
            }
        }
    }

    component ToggleSetting: Rectangle {
        id: ts
        property string title
        property string key

        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: 10
        color: root.surface

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12

            Text {
                Layout.fillWidth: true
                text: ts.title
                color: root.fg
                font.pixelSize: 14
            }

            Switch {
                checked: Boolean(root.config[ts.key])
                onToggled: root.update(ts.key, checked)
            }
        }
    }
}