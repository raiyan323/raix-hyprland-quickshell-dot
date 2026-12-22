import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Rectangle {
    id: root

    // ================= AUTHENTICATION =================

    property string statusMessage: "Sign in to continue"
    property bool authError: false
    property bool authenticating: false
    property string username: "raiyan"

    signal authenticate(string password)

    // ================= PIXEL THEME =================

    readonly property color accent: "#c4b5fd"
    readonly property color accentHover: "#e0d4ff"
    readonly property color accentDark: "#7864ac"

    readonly property color textColor: "#f1eaff"
    readonly property color muted: "#aaa4c0"

    readonly property color panelColor: "#e6171829"
    readonly property color inputColor: "#ed191b2d"

    readonly property color borderColor: "#655d83"
    readonly property color shadowColor: "#10101e"

    readonly property color errorColor: "#ff849b"

    readonly property string mainFont: "Inter"
    readonly property string monoFont: "JetBrainsMono Nerd Font"

    color: "#101520"

    // ================= WALLPAPER =================

    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("assets/wallpaper.png")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#450b0b18"
    }

    // ================= PIXEL CLOCK =================

    PixelClock {
        id: loginClock

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 65

        pixelSize: 16
        lineWidth: 120

        pixelColor: "#e0d1ff"
        shadowColor: "#49366b"
        lineColor: "#b49ade"

        showSeconds: false
    }

    // ================= DATE =================

    Text {
        id: loginDate

        anchors.top: loginClock.bottom
        anchors.topMargin: 20
        anchors.horizontalCenter: loginClock.horizontalCenter

        text: Qt.formatDate(
            loginClock.currentTime,
            "dddd, MMMM dd"
        ).toUpperCase()

        color: root.accent

        font.family: root.monoFont
        font.pixelSize: 17
        font.letterSpacing: 3
        font.weight: Font.Bold

        style: Text.Outline
        styleColor: "#700e0a1c"
    }

    // ================= LOGIN CONTENT =================

    ColumnLayout {
        id: loginContent

        anchors.centerIn: parent
        anchors.verticalCenterOffset: 85

        width: Math.max(0, Math.min(350, root.width - 48))

        spacing: 14

        // ================= PIXEL AVATAR =================

        Item {
            id: avatar

            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 132
            Layout.preferredHeight: 132

            // Pixel shadow

            Rectangle {
                x: 5
                y: 7
                width: parent.width
                height: parent.height
                color: root.shadowColor
            }

            // Outer pixel frame

            Rectangle {
                anchors.fill: parent
                color: root.accentDark
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                color: "#222035"
            }

            // Avatar image

            Image {
                id: avatarImage

                anchors.fill: parent
                anchors.margins: 9

                source: Qt.resolvedUrl("assets/avater.png")
                fillMode: Image.PreserveAspectCrop

                smooth: false
                asynchronous: true
                clip: true
            }

            // Pixel corner decorations

            Repeater {
                model: 4

                delegate: Item {
                    required property int index

                    width: 17
                    height: 17

                    x: index % 2 === 0
                       ? 0 : avatar.width - width

                    y: index < 2
                       ? 0 : avatar.height - height

                    Rectangle {
                        width: 17
                        height: 4

                        x: index === 1 || index === 3 ? 0 : 0
                        y: index >= 2 ? 13 : 0

                        color: root.accent
                    }

                    Rectangle {
                        width: 4
                        height: 17

                        x: index % 2 === 0 ? 0 : 13
                        y: 0

                        color: root.accent
                    }
                }
            }
        }

        // ================= USERNAME =================

        Text {
            Layout.fillWidth: true

            text: root.username.toUpperCase()

            color: root.textColor

            font.family: root.monoFont
            font.pixelSize: 30
            font.weight: Font.Bold
            font.letterSpacing: 4

            horizontalAlignment: Text.AlignHCenter

            style: Text.Outline
            styleColor: "#800e0a1c"
        }

        // ================= STATUS =================

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 6
                Layout.preferredHeight: 6

                color: root.authError
                       ? root.errorColor
                       : root.accent
            }

            Text {
                text: root.statusMessage

                color: root.authError
                       ? root.errorColor
                       : root.muted

                font.family: root.monoFont
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            Rectangle {
                Layout.preferredWidth: 6
                Layout.preferredHeight: 6

                color: root.authError
                       ? root.errorColor
                       : root.accent
            }
        }

        Item {
            Layout.preferredHeight: 8
        }

        // ================= PASSWORD FIELD =================

        Item {
            id: passwordContainer

            Layout.fillWidth: true
            Layout.preferredHeight: 60

            // Pixel shadow

            Rectangle {
                x: 4
                y: 5
                width: parent.width
                height: parent.height

                color: root.shadowColor
            }

            // Pixel border

            Rectangle {
                anchors.fill: parent

                color: root.authError
                       ? root.errorColor
                       : passwordField.activeFocus
                         ? root.accent
                         : root.borderColor

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 3

                color: root.inputColor
            }

            RowLayout {
                anchors.fill: parent

                anchors.leftMargin: 16
                anchors.rightMargin: 12

                spacing: 12

                // ================= PIXEL LOCK =================

                Item {
                    Layout.preferredWidth: 22
                    Layout.preferredHeight: 24

                    Rectangle {
                        x: 5
                        y: 1
                        width: 12
                        height: 12

                        color: root.accent
                    }

                    Rectangle {
                        x: 8
                        y: 4
                        width: 6
                        height: 9

                        color: "#242237"
                    }

                    Rectangle {
                        x: 1
                        y: 10
                        width: 20
                        height: 13

                        color: root.accent
                    }

                    Rectangle {
                        x: 9
                        y: 14
                        width: 4
                        height: 6

                        color: "#242237"
                    }
                }

                // ================= PASSWORD INPUT =================

                TextField {
                    id: passwordField

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    placeholderText: "Password"
                    placeholderTextColor: root.muted

                    color: root.textColor

                    font.family: root.monoFont
                    font.pixelSize: 16

                    echoMode: showPassword.checked
                              ? TextInput.Normal
                              : TextInput.Password

                    passwordCharacter: "●"

                    background: Item {}

                    enabled: !root.authenticating
                    selectByMouse: true

                    onAccepted: root.submitPassword()
                }

                // ================= PIXEL EYE =================

                ToolButton {
                    id: showPassword

                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 38

                    checkable: true
                    checked: false

                    enabled: !root.authenticating
                    focusPolicy: Qt.NoFocus

                    Accessible.name: checked
                                     ? "Hide password"
                                     : "Show password"

                    background: Rectangle {
                        color: showPassword.hovered
                               ? "#443a60"
                               : "transparent"
                    }

                    contentItem: Item {
                        id: eye

                        // Pixel eye sprite

                        property var pixels: [
                            "0011111100",
                            "0100000010",
                            "1000110001",
                            "1000110001",
                            "0100000010",
                            "0011111100"
                        ]

                        Item {
                            anchors.centerIn: parent

                            width: 20
                            height: 12

                            Repeater {
                                model: 60

                                delegate: Rectangle {
                                    required property int index

                                    property int px: index % 10
                                    property int py: Math.floor(index / 10)

                                    x: px * 2
                                    y: py * 2

                                    width: 2
                                    height: 2

                                    color: root.accent

                                    visible: eye.pixels[py][px] === "1"
                                }
                            }

                            Repeater {
                                model: showPassword.checked ? 0 : 8

                                delegate: Rectangle {
                                    required property int index

                                    x: index * 2 + 2
                                    y: index * 2 - 1

                                    width: 3
                                    height: 3

                                    color: root.accentHover
                                }
                            }
                        }
                    }

                    onClicked: passwordField.forceActiveFocus()
                }
            }
        }

        // ================= PIXEL LOGIN BUTTON =================

        Item {
            id: buttonContainer

            Layout.fillWidth: true
            Layout.preferredHeight: 58

            Button {
                id: loginButton

                anchors.fill: parent

                enabled: !root.authenticating

                text: root.authenticating
                      ? "SIGNING IN..."
                      : "SIGN IN  >"

                background: Item {

                    // 3D pixel shadow

                    Rectangle {
                        x: 4
                        y: 5
                        width: parent.width
                        height: parent.height

                        color: "#514276"
                    }

                    // Main button

                    Rectangle {
                        anchors.fill: parent

                        color: loginButton.down
                               ? root.accentDark
                               : loginButton.hovered
                                 ? root.accentHover
                                 : root.accent

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }
                    }

                    // Top highlight

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top

                        anchors.margins: 3

                        height: 3
                        color: "#eee6ff"
                        opacity: 0.8
                    }

                    // Bottom pixel edge

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom

                        height: 4
                        color: root.accentDark
                    }
                }

                contentItem: Text {
                    text: loginButton.text

                    color: "#272039"

                    font.family: root.monoFont
                    font.pixelSize: 19
                    font.weight: Font.Bold
                    font.letterSpacing: 3

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: root.submitPassword()
            }
        }
    }

    // ================= PIXEL FOOTER =================

    RowLayout {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 25
        anchors.horizontalCenter: parent.horizontalCenter

        spacing: 10

        Rectangle {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 8
            color: root.accent
        }

        Rectangle {
            Layout.preferredWidth: 35
            Layout.preferredHeight: 2
            color: root.accentDark
        }

        Text {
            text: "RAIX // SYSTEM"

            color: root.accent

            font.family: root.monoFont
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: 2
        }

        Rectangle {
            Layout.preferredWidth: 35
            Layout.preferredHeight: 2
            color: root.accentDark
        }

        Rectangle {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 8
            color: root.accent
        }
    }

    // ================= AUTH FUNCTION =================

    function submitPassword() {
        if (root.authenticating)
            return

        if (passwordField.text.length === 0)
            return

        const password = passwordField.text

        passwordField.clear()
        showPassword.checked = false

        root.authenticate(password)
    }

    Component.onCompleted: {
        passwordField.forceActiveFocus()
    }
}