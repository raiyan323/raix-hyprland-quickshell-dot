
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell
import Quickshell.Io

Item {
    id: root

    // =====================================================
    // CONFIG
    // =====================================================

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

    property var config: Object.assign({}, defaults)

    property bool ready: false
    property bool loading: false
    property bool saving: false

    // =====================================================
    // CONFIG FUNCTIONS
    // =====================================================

    function loadConfig() {
        if (loading)
            return

        loading = true

        try {
            const raw = configFile.text()

            const parsed = raw.trim().length > 0
                ? JSON.parse(raw)
                : {}

            config = Object.assign({}, defaults, parsed)
        } catch (error) {
            console.warn("System settings JSON error:", error)
            config = Object.assign({}, defaults)
        }

        ready = true
        loading = false
    }

    function saveConfig() {
        if (!ready || loading || saving)
            return

        saving = true
        configFile.setText(JSON.stringify(config, null, 2))
    }

    function update(key, value) {
        if (!ready)
            return

        let next = Object.assign({}, config)
        next[key] = value

        config = next
        saveConfig()
    }

    function updateColor(key, value) {
        if (!/^#[0-9a-fA-F]{6}$/.test(value))
            return

        update(key, value)
    }

    function resetConfig() {
        config = Object.assign({}, defaults)
        saveConfig()
    }

    // =====================================================
    // FILE VIEW
    // =====================================================

    FileView {
        id: configFile

        path: root.configPath
        watchChanges: true

        onLoaded: root.loadConfig()

        onFileChanged: {
            if (!root.saving)
                reload()
        }

        onSaved: {
            root.saving = false
        }

        onLoadFailed: error => {
            console.warn("Settings load failed:", error)

            if (!root.ready) {
                root.config = Object.assign({}, root.defaults)
                root.ready = true
                root.saveConfig()
            }
        }

        onSaveFailed: error => {
            root.saving = false
            console.warn("Settings save failed:", error)
        }
    }

    // =====================================================
    // MAIN UI
    // =====================================================

    Flickable {
        anchors.fill: parent
        anchors.margins: 24

        contentWidth: width
        contentHeight: contentColumn.implicitHeight

        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
        }

        ColumnLayout {
            id: contentColumn

            width: parent.width
            spacing: 14

            // HEADER

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    text: "System"

                    color: "#e4e8ef"
                    font.family: "Inter"
                    font.pixelSize: 27
                    font.weight: Font.DemiBold
                }

                Text {
                    text: "Customize your system popups and appearance."

                    color: "#929ba8"
                    font.family: "Inter"
                    font.pixelSize: 13
                }
            }

            // PREVIEW

            SectionTitle {
                text: "Preview"
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 160

                radius: 16
                color: "#11151b"

                Rectangle {
                    width: Math.min(parent.width - 24, 300)
                    height: 124

                    anchors.centerIn: parent

                    radius: Number(root.config.popupRadius)
                    color: Qt.rgba(
                        Qt.color(root.config.popupBackground).r,
                        Qt.color(root.config.popupBackground).g,
                        Qt.color(root.config.popupBackground).b,
                        Number(root.config.popupOpacity)
                    )

                    border.width: Number(root.config.popupBorderWidth)
                    border.color: root.config.popupBorderColor

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: "󰤨  Wi-Fi"

                                color: root.config.popupForeground
                                font.family: root.config.popupFontFamily
                                font.pixelSize: Number(root.config.popupFontSize) + 3
                                font.weight: Font.DemiBold
                            }

                            Item {
                                Layout.fillWidth: true
                            }

                            Text {
                                text: "ON"

                                color: root.config.popupAccent
                                font.family: root.config.popupFontFamily
                                font.pixelSize: Number(root.config.popupFontSize)
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1
                            color: root.config.popupBorderColor
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 38

                            radius: Number(root.config.popupButtonRadius)
                            color: root.config.popupSurface

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10

                                Text {
                                    text: "󰤨"
                                    color: root.config.popupAccent
                                    font.pixelSize: Number(root.config.popupIconSize)
                                    font.family: "JetBrainsMono Nerd Font"
                                }

                                Text {
                                    text: "Connected network"
                                    color: root.config.popupForeground
                                    font.family: root.config.popupFontFamily
                                    font.pixelSize: Number(root.config.popupFontSize)
                                }
                            }
                        }

                        Text {
                            text: "Appearance preview"

                            color: root.config.popupMuted
                            font.family: root.config.popupFontFamily
                            font.pixelSize: Number(root.config.popupFontSize) - 2
                        }
                    }
                }
            }

            // APPEARANCE

            SectionTitle {
                text: "Appearance"
            }

            ColorSetting {
                title: "Background"
                value: root.config.popupBackground
                onChanged: value => root.updateColor("popupBackground", value)
            }

            NumberSetting {
                title: "Background opacity"
                value: Math.round(Number(root.config.popupOpacity) * 100)
                minimum: 30
                maximum: 100
                suffix: "%"

                onChanged: value =>
                    root.update("popupOpacity", value / 100)
            }

            ColorSetting {
                title: "Surface"
                value: root.config.popupSurface
                onChanged: value => root.updateColor("popupSurface", value)
            }

            ColorSetting {
                title: "Hover color"
                value: root.config.popupHover
                onChanged: value => root.updateColor("popupHover", value)
            }

            ColorSetting {
                title: "Border color"
                value: root.config.popupBorderColor
                onChanged: value => root.updateColor("popupBorderColor", value)
            }

            ColorSetting {
                title: "Text color"
                value: root.config.popupForeground
                onChanged: value => root.updateColor("popupForeground", value)
            }

            ColorSetting {
                title: "Muted text"
                value: root.config.popupMuted
                onChanged: value => root.updateColor("popupMuted", value)
            }

            ColorSetting {
                title: "Accent color"
                value: root.config.popupAccent
                onChanged: value => root.updateColor("popupAccent", value)
            }

            // SIZE

            SectionTitle {
                text: "Size & Shape"
            }

            NumberSetting {
                title: "Corner radius"
                value: Number(root.config.popupRadius)
                minimum: 0
                maximum: 40
                suffix: "px"

                onChanged: value => root.update("popupRadius", value)
            }

            NumberSetting {
                title: "Border width"
                value: Number(root.config.popupBorderWidth)
                minimum: 0
                maximum: 5
                suffix: "px"

                onChanged: value => root.update("popupBorderWidth", value)
            }

            NumberSetting {
                title: "Popup width"
                value: Number(root.config.popupWidth)
                minimum: 280
                maximum: 600
                suffix: "px"

                onChanged: value => root.update("popupWidth", value)
            }

            NumberSetting {
                title: "Button radius"
                value: Number(root.config.popupButtonRadius)
                minimum: 0
                maximum: 30
                suffix: "px"

                onChanged: value => root.update("popupButtonRadius", value)
            }

            NumberSetting {
                title: "Button height"
                value: Number(root.config.popupButtonHeight)
                minimum: 40
                maximum: 100
                suffix: "px"

                onChanged: value => root.update("popupButtonHeight", value)
            }

            // TYPOGRAPHY

            SectionTitle {
                text: "Typography & Icons"
            }

            NumberSetting {
                title: "Font size"
                value: Number(root.config.popupFontSize)
                minimum: 9
                maximum: 24
                suffix: "px"

                onChanged: value => root.update("popupFontSize", value)
            }

            NumberSetting {
                title: "Icon size"
                value: Number(root.config.popupIconSize)
                minimum: 12
                maximum: 40
                suffix: "px"

                onChanged: value => root.update("popupIconSize", value)
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 62

                radius: 12
                color: "#20242b"

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12

                    Text {
                        text: "Font family"
                        color: "#e4e8ef"
                        font.family: "Inter"
                        font.pixelSize: 13
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    TextField {
                        id: fontInput

                        Layout.preferredWidth: 160
                        Layout.preferredHeight: 36

                        text: root.config.popupFontFamily

                        color: "#e4e8ef"
                        font.family: "Inter"
                        font.pixelSize: 12

                        selectByMouse: true

                        background: Rectangle {
                            radius: 8
                            color: "#15191f"
                            border.color: "#414751"
                        }

                        onEditingFinished: {
                            const family = text.trim()

                            if (family.length > 0)
                                root.update("popupFontFamily", family)
                            else
                                text = root.config.popupFontFamily
                        }
                    }
                }
            }

            // RESET

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 46

                radius: 12

                color: resetMouse.containsMouse
                    ? "#39424e"
                    : "#29313b"

                Text {
                    anchors.centerIn: parent

                    text: "󰜉   Reset system defaults"

                    color: "#e4e8ef"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 13
                }

                MouseArea {
                    id: resetMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: root.resetConfig()
                }
            }

            Item {
                Layout.preferredHeight: 12
            }
        }
    }

    // =====================================================
    // SECTION TITLE
    // =====================================================

    component SectionTitle: Text {
        Layout.fillWidth: true
        Layout.topMargin: 10

        color: "#aabccc"
        font.family: "Inter"
        font.pixelSize: 16
        font.weight: Font.DemiBold
    }

    // =====================================================
    // NUMBER SETTING
    // =====================================================

    component NumberSetting: Rectangle {
        id: numberRow

        required property string title
        required property real value
        required property real minimum
        required property real maximum

        property string suffix: ""
        property real currentValue: value

        signal changed(real value)

        Layout.fillWidth: true
        Layout.preferredHeight: 72

        radius: 12
        color: "#20242b"

        onValueChanged: currentValue = value

        function updateFromMouse(mouseX) {
            const usable = Math.max(1, sliderArea.width - 18)
            const position = Math.max(0, Math.min(usable, mouseX - 9))
            const ratio = position / usable

            currentValue = Math.round(
                minimum + ratio * (maximum - minimum)
            )
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Text {
                Layout.preferredWidth: 115

                text: numberRow.title
                color: "#e4e8ef"

                font.family: "Inter"
                font.pixelSize: 12

                elide: Text.ElideRight
            }

            Item {
                id: sliderArea

                Layout.fillWidth: true
                Layout.preferredHeight: 36

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 9
                    anchors.rightMargin: 9

                    anchors.verticalCenter: parent.verticalCenter

                    height: 5
                    radius: 3
                    color: "#414751"

                    Rectangle {
                        width: {
                            const range =
                                numberRow.maximum - numberRow.minimum

                            if (range <= 0)
                                return 0

                            return (
                                (numberRow.currentValue -
                                numberRow.minimum) / range
                            ) * parent.width
                        }

                        height: parent.height
                        radius: 3
                        color: "#aabccc"
                    }
                }

                Rectangle {
                    width: 18
                    height: 18
                    radius: 9

                    anchors.verticalCenter: parent.verticalCenter

                    x: {
                        const range =
                            numberRow.maximum - numberRow.minimum

                        if (range <= 0)
                            return 9

                        return 9 +
                            ((numberRow.currentValue -
                            numberRow.minimum) / range) *
                            (sliderArea.width - 18)
                    }

                    color: "#e4e8ef"
                    border.width: 2
                    border.color: "#8794a5"
                }

                MouseArea {
                    id: sliderMouse

                    anchors.fill: parent
                    preventStealing: true

                    cursorShape: Qt.PointingHandCursor

                    onPressed: mouse =>
                        numberRow.updateFromMouse(mouse.x)

                    onPositionChanged: mouse => {
                        if (pressed)
                            numberRow.updateFromMouse(mouse.x)
                    }

                    onReleased: {
                        numberRow.changed(numberRow.currentValue)
                    }
                }
            }

            Text {
                Layout.preferredWidth: 48

                text: Math.round(numberRow.currentValue) +
                    numberRow.suffix

                color: "#aabccc"
                horizontalAlignment: Text.AlignRight

                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
            }
        }
    }

    // =====================================================
    // COLOR SETTING
    // =====================================================

    component ColorSetting: Rectangle {
        id: colorRow

        required property string title
        required property color value

        signal changed(string value)

        Layout.fillWidth: true
        Layout.preferredHeight: 88

        radius: 12
        color: "#20242b"

        property var palette: [
            "#171b22",
            "#101216",
            "#242830",
            "#303844",
            "#45505f",
            "#64748b",
            "#aabccc",
            "#e4e8ef"
        ]

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 6

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: colorRow.title

                    color: "#e4e8ef"
                    font.family: "Inter"
                    font.pixelSize: 12
                }

                Item {
                    Layout.fillWidth: true
                }

                Rectangle {
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 18

                    radius: 5
                    color: colorRow.value
                    border.color: "#69717d"
                }

                TextField {
                    id: colorInput

                    Layout.preferredWidth: 94
                    Layout.preferredHeight: 28

                    text: colorRow.value.toString()

                    color: "#e4e8ef"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11

                    selectByMouse: true

                    background: Rectangle {
                        radius: 6
                        color: "#15191f"
                    }

                    onEditingFinished: {
                        if (/^#[0-9a-fA-F]{6}$/.test(text))
                            colorRow.changed(text)
                        else
                            text = colorRow.value.toString()
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: colorRow.palette

                    delegate: Rectangle {
                        required property string modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 24

                        radius: 6
                        color: modelData

                        border.width:
                            colorRow.value.toString().toLowerCase() ===
                            modelData.toLowerCase() ? 2 : 1

                        border.color:
                            colorRow.value.toString().toLowerCase() ===
                            modelData.toLowerCase()
                                ? "#e4e8ef"
                                : "#454d59"

                        MouseArea {
                            anchors.fill: parent

                            cursorShape: Qt.PointingHandCursor

                            onClicked: colorRow.changed(modelData)
                        }
                    }
                }
            }
        }
    }
}
