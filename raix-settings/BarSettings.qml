import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    required property var config

    readonly property color fg: "#e4e8ef"
    readonly property color muted: "#969da8"
    readonly property color surface: "#20242b"
    readonly property color line: "#363c46"
    readonly property color accent: "#aabccc"

    readonly property var colors: [
        "#000000",
        "#101216",
        "#171b22",
        "#20242b",
        "#303843",
        "#475569",
        "#718096",
        "#93b4ce",
        "#b0b8c4",
        "#ffffff",
        "#667d73",
        "#d4a574",
        "#b86b6b"
    ]

    function save() {
        config.saveConfig()
    }

    ScrollView {
        id: scroll

        anchors.fill: parent
        anchors.margins: 22

        clip: true
        contentWidth: availableWidth

        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: scroll.availableWidth
            spacing: 10

            // ================= HEADER =================

            Text {
                text: "Bar"
                color: root.fg
                font.family: "Inter"
                font.pixelSize: 28
                font.weight: Font.DemiBold
            }

            Text {
                text: "Appearance and layout"
                color: root.muted
                font.family: "Inter"
                font.pixelSize: 14

                Layout.bottomMargin: 6
            }

            // ================= LIVE PREVIEW =================

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 86

                radius: 12
                color: "#303640"

                Rectangle {
                    anchors.centerIn: parent

                    width: parent.width - 24
                    height: Math.min(66, root.config.barHeight)

                    radius: root.config.barRadius

                    color: Qt.rgba(
                        root.config.barColor.r,
                        root.config.barColor.g,
                        root.config.barColor.b,
                        root.config.barOpacity
                    )

                    border.width: root.config.borderWidth
                    border.color: root.config.borderColor

                    Text {
                        anchors.centerIn: parent

                        text: "󰔛   12:45  ·  Raix Bar"
                        color: root.config.fontColor

                        font.family: root.config.fontFamily
                        font.pixelSize: root.config.fontSize
                    }
                }
            }

            // ================= APPEARANCE =================

            SectionTitle {
                text: "APPEARANCE"
            }

            ColorSetting {
                title: "Background color"
                current: root.config.barColor

                onPicked: function(value) {
                    root.config.barColor = value
                    root.save()
                }
            }

            NumberSetting {
                title: "Background opacity"

                minimum: 0
                maximum: 1
                step: 0.01
                current: root.config.barOpacity
                percent: true

                onEdited: function(value) {
                    root.config.barOpacity = value
                }

                onCommit: root.save()
            }

            ColorSetting {
                title: "Border color"
                current: root.config.borderColor

                onPicked: function(value) {
                    root.config.borderColor = value
                    root.save()
                }
            }

            NumberSetting {
                title: "Border width"

                minimum: 0
                maximum: 5
                current: root.config.borderWidth

                onEdited: function(value) {
                    root.config.borderWidth = Math.round(value)
                }

                onCommit: root.save()
            }

            // ================= LAYOUT =================

            SectionTitle {
                text: "LAYOUT"
            }

            NumberSetting {
                title: "Corner radius"

                minimum: 0
                maximum: 50
                current: root.config.barRadius

                onEdited: function(value) {
                    root.config.barRadius = Math.round(value)
                }

                onCommit: root.save()
            }

            NumberSetting {
                title: "Bar height"

                minimum: 24
                maximum: 80
                current: root.config.barHeight

                onEdited: function(value) {
                    root.config.barHeight = Math.round(value)
                }

                onCommit: root.save()
            }

            NumberSetting {
                title: "Top margin"

                minimum: 0
                maximum: 40
                current: root.config.topMargin

                onEdited: function(value) {
                    root.config.topMargin = Math.round(value)
                }

                onCommit: root.save()
            }

            NumberSetting {
                title: "Side margin"

                minimum: 0
                maximum: 100
                current: root.config.sideMargin

                onEdited: function(value) {
                    root.config.sideMargin = Math.round(value)
                }

                onCommit: root.save()
            }

            // ================= TYPOGRAPHY =================

            SectionTitle {
                text: "TYPOGRAPHY"
            }

            ColorSetting {
                title: "Font color"
                current: root.config.fontColor

                onPicked: function(value) {
                    root.config.fontColor = value
                    root.save()
                }
            }

            NumberSetting {
                title: "Font size"

                minimum: 8
                maximum: 32
                current: root.config.fontSize

                onEdited: function(value) {
                    root.config.fontSize = Math.round(value)
                }

                onCommit: root.save()
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 56

                radius: 10
                color: root.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12

                    Text {
                        text: "Font family"
                        color: root.fg
                        font.family: "Inter"
                        font.pixelSize: 14
                        Layout.fillWidth: true
                    }

                    ComboBox {
                        id: fontPicker

                        Layout.preferredWidth: 180
                        Layout.preferredHeight: 32

                        model: [
                            "JetBrainsMono Nerd Font",
                            "JetBrains Mono",
                            "Inter",
                            "Noto Sans",
                            "FiraCode Nerd Font",
                            "Iosevka",
                            "Monospace",
                            "Sans Serif"
                        ]

                        currentIndex: Math.max(
                            0, model.indexOf(root.config.fontFamily)
                        )

                        onActivated: function(index) {
                            root.config.fontFamily = model[index]
                            root.save()
                        }

                        background: Rectangle {
                            radius: 7
                            color: "#15181e"
                            border.color: root.line
                        }

                        contentItem: Text {
                            text: fontPicker.displayText
                            color: root.fg
                            font.family: "Inter"
                            font.pixelSize: 12
                            leftPadding: 8
                            rightPadding: 20
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            // ================= RESET =================

            Button {
                id: resetButton

                Layout.fillWidth: true
                Layout.preferredHeight: 38
                Layout.topMargin: 8

                text: "Reset to defaults"

                onClicked: root.config.resetConfig()

                background: Rectangle {
                    radius: 9
                    color: resetButton.hovered ? "#343b46" : root.surface
                    border.color: root.line
                }

                contentItem: Text {
                    text: resetButton.text
                    color: root.fg
                    font.family: "Inter"
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Item {
                Layout.preferredHeight: 6
            }
        }
    }

    // ================= SECTION TITLE =================

    component SectionTitle: Text {
        color: root.muted
        font.family: "Inter"
        font.pixelSize: 11
        font.weight: Font.DemiBold
        font.letterSpacing: 1.3

        Layout.topMargin: 10
        Layout.leftMargin: 3
    }

    // ================= COLOR SETTING =================

    component ColorSetting: Rectangle {
        id: cs

        property string title
        property color current

        signal picked(string value)

        Layout.fillWidth: true
        Layout.preferredHeight: paletteOpen ? 174 : 52

        property bool paletteOpen: false

        radius: 10
        color: root.surface

        RowLayout {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right

            anchors.leftMargin: 12
            anchors.rightMargin: 12

            height: 52
            spacing: 10

            Text {
                text: cs.title
                color: root.fg
                font.family: "Inter"
                font.pixelSize: 14
                Layout.fillWidth: true
            }

            Text {
                text: cs.current.toString().toUpperCase()
                color: root.muted
                font.family: "JetBrains Mono"
                font.pixelSize: 12
            }

            Rectangle {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 28

                radius: 7
                color: cs.current
                border.width: 1
                border.color: "#69717d"

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: cs.paletteOpen = !cs.paletteOpen
                }
            }
        }

        Item {
            visible: cs.paletteOpen

            anchors.top: parent.top
            anchors.topMargin: 54
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 12
            anchors.rightMargin: 12

            height: 110

            Flow {
                id: swatches

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 6

                Repeater {
                    model: root.colors

                    delegate: Rectangle {
                        id: swatch

                        required property string modelData

                        width: 25
                        height: 25
                        radius: 6

                        color: modelData
                        border.width: 1
                        border.color: "#606875"

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                cs.picked(swatch.modelData)
                                cs.paletteOpen = false
                            }
                        }
                    }
                }
            }

            TextField {
                id: hexInput

                anchors.top: swatches.bottom
                anchors.topMargin: 8
                anchors.left: parent.left
                anchors.right: parent.right

                height: 30

                text: cs.current.toString()
                placeholderText: "#171b22"

                color: root.fg
                font.family: "JetBrains Mono"
                font.pixelSize: 12

                selectByMouse: true

                background: Rectangle {
                    radius: 6
                    color: "#15181e"
                    border.color: root.line
                }

                onAccepted: {
                    const hex = text.trim()

                    if (/^#[0-9a-fA-F]{6}$/.test(hex)) {
                        cs.picked(hex)
                        cs.paletteOpen = false
                    }
                }
            }
        }
    }

    // ================= NUMBER SETTING =================

    component NumberSetting: Rectangle {
        id: ns

        property string title
        property real minimum: 0
        property real maximum: 100
        property real step: 1
        property real current: 0
        property bool percent: false

        signal edited(real value)
        signal commit()

        Layout.fillWidth: true
        Layout.preferredHeight: 52

        radius: 10
        color: root.surface

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            Text {
                text: ns.title
                color: root.fg
                font.family: "Inter"
                font.pixelSize: 14
                Layout.fillWidth: true
            }

            Slider {
                id: slider

                Layout.preferredWidth: 112
                Layout.preferredHeight: 28

                from: ns.minimum
                to: ns.maximum
                stepSize: ns.step
                value: ns.current

                onMoved: ns.edited(value)

                onPressedChanged: {
                    if (!pressed)
                        ns.commit()
                }

                background: Rectangle {
                    x: slider.leftPadding
                    y: slider.topPadding +
                       (slider.availableHeight - height) / 2

                    width: slider.availableWidth
                    height: 4
                    radius: 2
                    color: "#414751"

                    Rectangle {
                        width: slider.visualPosition * parent.width
                        height: parent.height
                        radius: 2
                        color: root.accent
                    }
                }

                handle: Rectangle {
                    x: slider.leftPadding +
                       slider.visualPosition *
                       (slider.availableWidth - width)

                    y: slider.topPadding +
                       (slider.availableHeight - height) / 2

                    width: 14
                    height: 14
                    radius: 7

                    color: slider.pressed ? "#ffffff" : root.accent
                }
            }

            Text {
                Layout.preferredWidth: 46

                text: ns.percent
                    ? Math.round(slider.value * 100) + "%"
                    : Math.round(slider.value) + " px"

                color: root.accent
                font.family: "JetBrains Mono"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}