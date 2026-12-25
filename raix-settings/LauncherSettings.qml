
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root

    property string configPath:
        Quickshell.env("HOME") +
        "/.config/quickshell/raix-settings/launcher.json"

    property var defaults: ({
        backgroundColor: "#171b22",
        backgroundOpacity: 0.75,
        foreground: "#e4e8ef",
        muted: "#aabccc",
        borderColor: "#303844",
        borderWidth: 3,
        accentColor: "#aabccc",
        uiFont: "JetBrainsMono Nerd Font",
        fontSize: 16,
        launcherWidth: 648,
        launcherHeight: 586,
        bottomMargin: 49,
        cornerRadius: 22,
        iconSize: 46,
        columns: 6,
        maxPinned: 18,
        padding: 23,
        spacing: 14,
        launcherForeground: "#e4e8ef",
        launcherMuted: "#aabccc",
        launcherBorderColor: "#303844",
        launcherBorderWidth: 3,
        launcherFontSize: 16,
        searchBackground: "#151a23",
        searchOpacity: 0.85,
        searchRadius: 14,
        searchBorderColor: "#343e4d",
        searchBorderWidth: 1,
        searchTextColor: "#e4e8ef",
        searchPlaceholderColor: "#8792a2",
        searchHeight: 48,
        searchPadding: 14,
        searchIconSize: 20,
        searchMargin: 0
    })

    property var config: ({})
    property bool configReady: false

    function loadConfig() {
        try {
            const parsed = JSON.parse(configFile.text())
            config = Object.assign({}, defaults, parsed)
        } catch (e) {
            config = Object.assign({}, defaults)
            console.warn("Launcher settings load:", e)
            saveConfig()
        }

        configReady = true
    }

    function saveConfig() {
        if (!configReady)
            return

        configFile.setText(
            JSON.stringify(config, null, 2)
        )
    }

    function update(key, value) {
        let next = Object.assign({}, config)
        next[key] = value
        config = next
        saveConfig()
    }

    function resetConfig() {
        config = Object.assign({}, defaults)
        saveConfig()
    }

    FileView {
        id: configFile

        path: root.configPath
        watchChanges: true

        onLoaded: root.loadConfig()

        onFileChanged: {
            reload()
        }

        onLoadFailed: error => {
            console.warn("Launcher settings file load failed:", error)
            root.config = Object.assign({}, root.defaults)
            root.configReady = true
        }

        onSaved: {
            console.log("Launcher settings saved")
        }

        onSaveFailed: error => {
            console.warn("Launcher settings save failed:", error)
        }
    }

    Component.onCompleted: {
        if (configFile.loaded)
            loadConfig()
    }

    Flickable {
        anchors.fill: parent
        anchors.margins: 24

        contentWidth: width
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: content

            width: parent.width
            spacing: 14

            Text {
                text: "Launcher"
                color: "#e4e8ef"
                font.family: "Inter"
                font.pixelSize: 27
                font.weight: Font.DemiBold
            }

            Text {
                text: "Customize your Raix application launcher."
                color: "#969da8"
                font.family: "Inter"
                font.pixelSize: 13
            }

            SectionTitle { text: "Appearance" }

            ColorSetting {
                title: "Background"
                value: root.config.backgroundColor ?? "#171b22"
                onChanged: value => root.update("backgroundColor", value)
            }

            NumberSetting {
                title: "Opacity"
                value: Math.round((root.config.backgroundOpacity ?? 0.75) * 100)
                minimum: 0
                maximum: 100
                suffix: "%"
                onChanged: value => root.update("backgroundOpacity", value / 100)
            }

            ColorSetting {
                title: "Text color"
                value: root.config.launcherForeground ?? "#e4e8ef"
                onChanged: value => root.update("launcherForeground", value)
            }

            ColorSetting {
                title: "Muted text"
                value: root.config.launcherMuted ?? "#aabccc"
                onChanged: value => root.update("launcherMuted", value)
            }

            ColorSetting {
                title: "Accent color"
                value: root.config.accentColor ?? "#aabccc"
                onChanged: value => root.update("accentColor", value)
            }

            ColorSetting {
                title: "Border color"
                value: root.config.launcherBorderColor ?? "#303844"
                onChanged: value => root.update("launcherBorderColor", value)
            }

            NumberSetting {
                title: "Border width"
                value: root.config.launcherBorderWidth ?? 3
                minimum: 0
                maximum: 5
                suffix: "px"
                onChanged: value => root.update("launcherBorderWidth", value)
            }

            NumberSetting {
                title: "Corner radius"
                value: root.config.cornerRadius ?? 22
                minimum: 0
                maximum: 60
                suffix: "px"
                onChanged: value => root.update("cornerRadius", value)
            }

            SectionTitle { text: "Window" }

            NumberSetting {
                title: "Width"
                value: root.config.launcherWidth ?? 648
                minimum: 400
                maximum: 1200
                suffix: "px"
                onChanged: value => root.update("launcherWidth", value)
            }

            NumberSetting {
                title: "Height"
                value: root.config.launcherHeight ?? 586
                minimum: 350
                maximum: 1000
                suffix: "px"
                onChanged: value => root.update("launcherHeight", value)
            }

            NumberSetting {
                title: "Bottom margin"
                value: root.config.bottomMargin ?? 49
                minimum: 0
                maximum: 200
                suffix: "px"
                onChanged: value => root.update("bottomMargin", value)
            }

            NumberSetting {
                title: "Padding"
                value: root.config.padding ?? 23
                minimum: 8
                maximum: 40
                suffix: "px"
                onChanged: value => root.update("padding", value)
            }

            NumberSetting {
                title: "Spacing"
                value: root.config.spacing ?? 14
                minimum: 4
                maximum: 24
                suffix: "px"
                onChanged: value => root.update("spacing", value)
            }

            SectionTitle { text: "Search Bar" }

            ColorSetting {
                title: "Search background"
                value: root.config.searchBackground ?? "#151a23"
                onChanged: value => root.update("searchBackground", value)
            }

            NumberSetting {
                title: "Search opacity"
                value: Math.round((root.config.searchOpacity ?? 0.85) * 100)
                minimum: 0
                maximum: 100
                suffix: "%"
                onChanged: value => root.update("searchOpacity", value / 100)
            }

            NumberSetting {
                title: "Search radius"
                value: root.config.searchRadius ?? 14
                minimum: 0
                maximum: 40
                suffix: "px"
                onChanged: value => root.update("searchRadius", value)
            }

            ColorSetting {
                title: "Search border"
                value: root.config.searchBorderColor ?? "#343e4d"
                onChanged: value => root.update("searchBorderColor", value)
            }

            NumberSetting {
                title: "Search border width"
                value: root.config.searchBorderWidth ?? 1
                minimum: 0
                maximum: 5
                suffix: "px"
                onChanged: value => root.update("searchBorderWidth", value)
            }

            ColorSetting {
                title: "Search text"
                value: root.config.searchTextColor ?? "#e4e8ef"
                onChanged: value => root.update("searchTextColor", value)
            }

            ColorSetting {
                title: "Placeholder text"
                value: root.config.searchPlaceholderColor ?? "#8792a2"
                onChanged: value => root.update("searchPlaceholderColor", value)
            }

            NumberSetting {
                title: "Search height"
                value: root.config.searchHeight ?? 48
                minimum: 32
                maximum: 80
                suffix: "px"
                onChanged: value => root.update("searchHeight", value)
            }

            NumberSetting {
                title: "Search padding"
                value: root.config.searchPadding ?? 14
                minimum: 0
                maximum: 32
                suffix: "px"
                onChanged: value => root.update("searchPadding", value)
            }

            NumberSetting {
                title: "Search icon size"
                value: root.config.searchIconSize ?? 20
                minimum: 12
                maximum: 36
                suffix: "px"
                onChanged: value => root.update("searchIconSize", value)
            }

            NumberSetting {
                title: "Search margin"
                value: root.config.searchMargin ?? 0
                minimum: 0
                maximum: 40
                suffix: "px"
                onChanged: value => root.update("searchMargin", value)
            }

            SectionTitle { text: "Applications" }

            NumberSetting {
                title: "Icon size"
                value: root.config.iconSize ?? 46
                minimum: 20
                maximum: 80
                suffix: "px"
                onChanged: value => root.update("iconSize", value)
            }

            NumberSetting {
                title: "Grid columns"
                value: root.config.columns ?? 6
                minimum: 3
                maximum: 8
                onChanged: value => root.update("columns", value)
            }

            NumberSetting {
                title: "Maximum pinned"
                value: root.config.maxPinned ?? 18
                minimum: 6
                maximum: 24
                onChanged: value => root.update("maxPinned", value)
            }

            SectionTitle { text: "Typography" }

            NumberSetting {
                title: "Font size"
                value: root.config.launcherFontSize ?? 16
                minimum: 10
                maximum: 24
                suffix: "px"
                onChanged: value => root.update("launcherFontSize", value)
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 58
                radius: 12
                color: "#20242b"

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12

                    Text {
                        text: "Font family"
                        color: "#e4e8ef"
                        font.family: "Inter"
                        font.pixelSize: 14
                    }

                    Item { Layout.fillWidth: true }

                    TextField {
                        Layout.preferredWidth: 220
                        Layout.preferredHeight: 34

                        text: root.config.uiFont ?? "JetBrainsMono Nerd Font"
                        color: "#e4e8ef"
                        font.family: "Inter"
                        font.pixelSize: 12
                        selectByMouse: true

                        background: Rectangle {
                            radius: 8
                            color: "#15191f"
                            border.color: "#414751"
                        }

                        onEditingFinished:
                            root.update("uiFont", text)
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44

                radius: 12
                color: resetMouse.containsMouse
                    ? "#39424e"
                    : "#29313b"

                Text {
                    anchors.centerIn: parent
                    text: "󰜉  Reset launcher defaults"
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

            Item { Layout.preferredHeight: 12 }
        }
    }

    component SectionTitle: Text {
        Layout.fillWidth: true
        Layout.topMargin: 8

        color: "#aabccc"
        font.family: "Inter"
        font.pixelSize: 16
        font.weight: Font.DemiBold
    }

    component NumberSetting: Rectangle {
        id: numberRow

        required property string title
        required property real value
        required property real minimum
        required property real maximum

        property string suffix: ""
        property real currentValue: value

        signal changed(real value)

        function updateSlider(mouseX) {
            const usableWidth = Math.max(1, sliderArea.width - 18)
            const position = Math.max(
                0,
                Math.min(usableWidth, mouseX - 9)
            )

            const ratio = position / usableWidth
            const rawValue = minimum + ratio * (maximum - minimum)

            currentValue = Math.max(
                minimum,
                Math.min(maximum, Math.round(rawValue))
            )
        }

        onValueChanged: currentValue = value

        Layout.fillWidth: true
        Layout.preferredHeight: 72

        radius: 12
        color: "#20242b"

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            Text {
                Layout.preferredWidth: 125
                text: numberRow.title
                color: "#e4e8ef"
                font.family: "Inter"
                font.pixelSize: 13
                elide: Text.ElideRight
            }

            Item {
                id: sliderArea

                Layout.fillWidth: true
                Layout.preferredHeight: 36

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 9
                    anchors.rightMargin: 9

                    height: 5
                    radius: 3
                    color: "#414751"

                    Rectangle {
                        width: {
                            const range = numberRow.maximum - numberRow.minimum
                            if (range <= 0)
                                return 0

                            return (
                                (numberRow.currentValue - numberRow.minimum) /
                                range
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
                        const range = numberRow.maximum - numberRow.minimum
                        if (range <= 0)
                            return 9

                        return 9 +
                            ((numberRow.currentValue - numberRow.minimum) /
                            range) * (sliderArea.width - 18)
                    }

                    color: sliderMouse.pressed ? "#ffffff" : "#dce4ed"
                    border.width: 2
                    border.color: "#8794a5"
                    z: 2
                }

                MouseArea {
                    id: sliderMouse

                    anchors.fill: parent
                    preventStealing: true
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onPressed: mouse => {
                        numberRow.updateSlider(mouse.x)
                    }

                    onPositionChanged: mouse => {
                        if (pressed)
                            numberRow.updateSlider(mouse.x)
                    }

                    onReleased: {
                        numberRow.changed(numberRow.currentValue)
                    }
                }
            }

            Text {
                Layout.preferredWidth: 55
                text: Math.round(numberRow.currentValue) + numberRow.suffix
                color: "#aabccc"
                horizontalAlignment: Text.AlignRight
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
            }
        }
    }

    component ColorSetting: Rectangle {
        id: colorRow

        required property string title
        required property color value

        signal changed(string value)

        Layout.fillWidth: true
        Layout.preferredHeight: 88

        radius: 12
        color: "#20242b"

        readonly property var palette: [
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
                    font.pixelSize: 13
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 18
                    radius: 5
                    color: colorRow.value
                    border.color: "#69717d"
                }

                TextField {
                    id: colorInput

                    Layout.preferredWidth: 95
                    Layout.preferredHeight: 28

                    text: colorRow.value.toString()
                    color: "#e4e8ef"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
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
                        Layout.preferredHeight: 25

                        radius: 6
                        color: modelData

                        border.width:
                            colorRow.value.toString() === modelData ? 2 : 1

                        border.color:
                            colorRow.value.toString() === modelData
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
