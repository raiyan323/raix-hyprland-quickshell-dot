import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: cs

    property string title
    property color current
    signal picked(string value)

    property bool paletteOpen: false
    property bool dragging: false
    property real h: 0
    property real s: 0
    property real v: 0
    readonly property color shown: dragging ? Qt.hsva(h, s, v, 1)
                                            : Qt.rgba(current.r, current.g, current.b, 1)

    readonly property var presets: [
        "#000000", "#101216", "#171b22", "#20242b", "#303843", "#475569", "#718096",
        "#93b4ce", "#a5b8e8", "#b0b8c4", "#ffffff", "#667d73", "#d4a574", "#b86b6b"
    ]

    function sync() {
        if (dragging)
            return
        if (current.hsvHue >= 0)
            h = current.hsvHue
        s = current.hsvSaturation
        v = current.hsvValue
    }

    function finish() {
        const value = Qt.hsva(h, s, v, 1).toString()
        picked(value)
        dragging = false
    }

    function clamp(x) { return Math.max(0, Math.min(1, x)) }

    onCurrentChanged: sync()
    Component.onCompleted: sync()

    Layout.fillWidth: true
    Layout.preferredHeight: paletteOpen ? body.implicitHeight + 64 : 52
    radius: 10
    color: "#20242b"
    clip: true

    Behavior on Layout.preferredHeight {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    RowLayout {
        x: 12
        width: parent.width - 24
        height: 52
        spacing: 10

        Text {
            Layout.fillWidth: true
            text: cs.title
            color: "#e4e8ef"
            font.family: "Inter"
            font.pixelSize: 14
        }

        Text {
            text: cs.shown.toString().toUpperCase()
            color: "#969da8"
            font.family: "JetBrains Mono"
            font.pixelSize: 12
        }

        Rectangle {
            Layout.preferredWidth: 32
            Layout.preferredHeight: 28
            radius: 7
            color: cs.shown
            border.width: 1
            border.color: "#69717d"

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: cs.paletteOpen = !cs.paletteOpen
            }
        }
    }

    ColumnLayout {
        id: body
        x: 12
        y: 54
        width: parent.width - 24
        spacing: 10
        visible: cs.paletteOpen

        // Saturation and brightness
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 130
            color: Qt.hsva(cs.h, 1, 1, 1)

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#ffffffff" }
                    GradientStop { position: 1; color: "#00ffffff" }
                }
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0; color: "#00000000" }
                    GradientStop { position: 1; color: "#ff000000" }
                }
            }

            Rectangle {
                x: cs.s * parent.width - 7
                y: (1 - cs.v) * parent.height - 7
                width: 14
                height: 14
                radius: 7
                color: "transparent"
                border.width: 2
                border.color: cs.v > 0.6 && cs.s < 0.4 ? "#000000" : "#ffffff"
            }

            MouseArea {
                anchors.fill: parent
                preventStealing: true
                cursorShape: Qt.CrossCursor

                function move(mouse) {
                    cs.s = cs.clamp(mouse.x / width)
                    cs.v = 1 - cs.clamp(mouse.y / height)
                }

                onPressed: mouse => { cs.dragging = true; move(mouse) }
                onPositionChanged: mouse => move(mouse)
                onReleased: cs.finish()
                onCanceled: cs.dragging = false
            }
        }

        // Hue
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 14
            radius: 7
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.000; color: "#ff0000" }
                GradientStop { position: 0.167; color: "#ffff00" }
                GradientStop { position: 0.333; color: "#00ff00" }
                GradientStop { position: 0.500; color: "#00ffff" }
                GradientStop { position: 0.667; color: "#0000ff" }
                GradientStop { position: 0.833; color: "#ff00ff" }
                GradientStop { position: 1.000; color: "#ff0000" }
            }

            Rectangle {
                x: cs.h * (parent.width - width)
                y: -2
                width: 18
                height: 18
                radius: 9
                color: Qt.hsva(cs.h, 1, 1, 1)
                border.width: 3
                border.color: "#ffffff"
            }

            MouseArea {
                anchors.fill: parent
                preventStealing: true
                cursorShape: Qt.PointingHandCursor

                function move(mouse) {
                    cs.h = Math.min(0.999, cs.clamp(mouse.x / width))
                }

                onPressed: mouse => { cs.dragging = true; move(mouse) }
                onPositionChanged: mouse => move(mouse)
                onReleased: cs.finish()
                onCanceled: cs.dragging = false
            }
        }

        Flow {
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: cs.presets

                Rectangle {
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
                        onClicked: cs.picked(parent.modelData)
                    }
                }
            }
        }

        TextField {
            id: hexInput
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            text: cs.shown.toString().toUpperCase()
            placeholderText: "#171B22"
            color: "#e4e8ef"
            font.family: "JetBrains Mono"
            font.pixelSize: 12
            selectByMouse: true

            background: Rectangle {
                radius: 6
                color: "#15181e"
                border.color: hexInput.activeFocus ? "#a5b8e8" : "#363c46"
            }

            onEditingFinished: {
                let value = text.trim()
                if (!value.startsWith("#"))
                    value = "#" + value
                if (/^#[0-9a-fA-F]{6}$/.test(value))
                    cs.picked(value)
                text = Qt.binding(() => cs.shown.toString().toUpperCase())
            }
        }
    }
}