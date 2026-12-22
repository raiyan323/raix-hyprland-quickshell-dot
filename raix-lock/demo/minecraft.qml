
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    // ================= AUTHENTICATION =================

    property string statusMessage: "Sign in to continue"
    property bool authError: false
    property bool authenticating: false
    property string username: "raiyan"

    signal authenticate(string password)

    // ================= PIXEL THEME =================

    readonly property color backgroundColor: "#10131c"
    readonly property color panelColor: "#202331"
    readonly property color panelLight: "#35394b"
    readonly property color panelDark: "#10121b"

    readonly property color stone: "#555b70"
    readonly property color stoneLight: "#777f95"

    readonly property color grass: "#548c36"
    readonly property color grassLight: "#83bb50"
    readonly property color grassDark: "#315522"

    readonly property color purple: "#b7a5ed"
    readonly property color textColor: "#f1efff"
    readonly property color muted: "#a6abc2"
    readonly property color errorColor: "#ff8181"

    readonly property string pixelFont: "JetBrainsMono Nerd Font"

    color: backgroundColor

    // ================= WALLPAPER =================

    Image {
        anchors.fill: parent

        source: Qt.resolvedUrl("assets/wallpaper.png")

        fillMode: Image.PreserveAspectCrop

        asynchronous: true
        cache: true
        smooth: false
    }

    // Dark overlay
    Rectangle {
        anchors.fill: parent
        color: "#400b0d19"
    }

    // ================= BACKGROUND SHADING =================

    Rectangle {
        anchors.fill: parent

        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#500b0d19"
            }

            GradientStop {
                position: 0.45
                color: "#100b0d19"
            }

            GradientStop {
                position: 1
                color: "#900b0d19"
            }
        }
    }

    // ================= CLOCK =================

    ColumnLayout {
        anchors.top: parent.top
        anchors.topMargin: Math.max(35, parent.height * 0.06)

        anchors.horizontalCenter: parent.horizontalCenter

        spacing: 4

        Text {
            id: clock

            Layout.alignment: Qt.AlignHCenter

            text: Qt.formatDateTime(new Date(), "hh:mm")

            color: root.textColor

            font.family: root.pixelFont
            font.pixelSize: 64
            font.weight: Font.Bold

            style: Text.Outline
            styleColor: "#700c101a"
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter

            spacing: 12

            Rectangle {
                Layout.preferredWidth: 35
                Layout.preferredHeight: 4

                color: root.grassLight
            }

            Text {
                id: dateLabel

                text: Qt.formatDateTime(
                    new Date(),
                    "ddd, MMM dd, yyyy"
                )

                color: root.textColor

                font.family: root.pixelFont
                font.pixelSize: 14
            }

            Rectangle {
                Layout.preferredWidth: 35
                Layout.preferredHeight: 4

                color: root.grassLight
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            clock.text = Qt.formatDateTime(
                new Date(), "hh:mm"
            )

            dateLabel.text = Qt.formatDateTime(
                new Date(), "ddd, MMM dd, yyyy"
            )
        }
    }

    // ================= LOGIN PANEL =================

    Rectangle {
        id: loginPanel

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        anchors.verticalCenterOffset: 55

        width: Math.min(parent.width - 40, 410)
        height: loginContent.implicitHeight + 48

        color: root.panelDark

        border.width: 2
        border.color: root.stone

        // Pixel-style shadow
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 6
            anchors.leftMargin: 6

            color: "#80000000"
            z: -1
        }

        // Top border highlight
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right

            height: 4

            color: root.stoneLight
        }

        // Inner panel
        Rectangle {
            anchors.fill: parent
            anchors.margins: 5

            color: root.panelColor
        }

        ColumnLayout {
            id: loginContent

            anchors.fill: parent
            anchors.margins: 24

            spacing: 12

            // ================= PIXEL CAT =================

            Rectangle {
                Layout.alignment: Qt.AlignHCenter

                Layout.preferredWidth: 100
                Layout.preferredHeight: 100

                color: "#191b29"

                border.width: 4
                border.color: root.stone

                // Pixel art cat
                Item {
                    id: catArt

                    anchors.centerIn: parent

                    width: 80
                    height: 80

                    property var pixels: [
                        "0000000000000000",
                        "0011000000001100",
                        "0011100000011100",
                        "0011110000111100",
                        "0011111111111100",
                        "0011111111111100",
                        "0011111111111100",
                        "0011551111551100",
                        "0011551111551100",
                        "0011111331111100",
                        "0011111111111100",
                        "0001111111111000",
                        "0000111111110000",
                        "0000011111100000",
                        "0000111111110000",
                        "0000111111110000"
                    ]

                    Repeater {
                        model: 256

                        Rectangle {
                            required property int index

                            width: 5
                            height: 5

                            x: (index % 16) * 5
                            y: Math.floor(index / 16) * 5

                            property string pixel:
                                catArt.pixels[
                                    Math.floor(index / 16)
                                ].charAt(index % 16)

                            color: pixel === "1"
                                   ? "#383448"
                                   : pixel === "3"
                                     ? "#d48caa"
                                     : pixel === "5"
                                       ? "#b8e56b"
                                       : "transparent"
                        }
                    }
                }
            }

            // ================= TITLE =================

            Text {
                Layout.fillWidth: true

                text: "WELCOME BACK"

                color: root.textColor

                font.family: root.pixelFont
                font.pixelSize: 23
                font.weight: Font.Bold

                horizontalAlignment: Text.AlignHCenter
            }

            // ================= STATUS =================

            RowLayout {
                Layout.fillWidth: true

                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 3

                    color: root.stone
                }

                Text {
                    text: root.statusMessage

                    color: root.authError
                           ? root.errorColor
                           : root.muted

                    font.family: root.pixelFont
                    font.pixelSize: 11
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 3

                    color: root.stone
                }
            }

            Item {
                Layout.preferredHeight: 4
            }

            // ================= USERNAME =================

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 50

                color: root.panelDark

                border.width: 2
                border.color: root.stone

                RowLayout {
                    anchors.fill: parent

                    anchors.leftMargin: 12
                    anchors.rightMargin: 12

                    spacing: 12

                    // Pixel user icon
                    Rectangle {
                        Layout.preferredWidth: 22
                        Layout.preferredHeight: 22

                        color: root.purple

                        Text {
                            anchors.centerIn: parent

                            text: "P"

                            color: root.panelDark

                            font.family: root.pixelFont
                            font.pixelSize: 15
                            font.weight: Font.Bold
                        }
                    }

                    Text {
                        Layout.fillWidth: true

                        text: root.username

                        color: root.textColor

                        font.family: root.pixelFont
                        font.pixelSize: 15
                    }
                }
            }

            // ================= PASSWORD =================

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 50

                color: root.panelDark

                border.width: 2

                border.color: root.authError
                              ? root.errorColor
                              : passwordField.activeFocus
                                ? root.purple
                                : root.stone

                RowLayout {
                    anchors.fill: parent

                    anchors.leftMargin: 12
                    anchors.rightMargin: 8

                    spacing: 10

                    Text {
                        text: "◆"

                        color: root.purple

                        font.pixelSize: 17
                    }

                    TextField {
                        id: passwordField

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        placeholderText: "Password"
                        placeholderTextColor: root.muted

                        color: root.textColor

                        font.family: root.pixelFont
                        font.pixelSize: 15

                        echoMode: showPassword.checked
                                  ? TextInput.Normal
                                  : TextInput.Password

                        passwordCharacter: "●"

                        background: Item {}

                        enabled: !root.authenticating

                        selectByMouse: true

                        onAccepted: root.submitPassword()
                    }

                    // Show / Hide password
                    ToolButton {
                        id: showPassword

                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 34

                        checkable: true
                        checked: false

                        focusPolicy: Qt.NoFocus

                        text: checked ? "HIDE" : "SHOW"

                        font.family: root.pixelFont
                        font.pixelSize: 9
                        font.weight: Font.Bold

                        background: Rectangle {
                            color: showPassword.hovered
                                   ? root.panelLight
                                   : "transparent"
                        }

                        contentItem: Text {
                            text: showPassword.text

                            color: root.purple

                            font: showPassword.font

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            passwordField.forceActiveFocus()
                        }
                    }
                }
            }

            // ================= LOGIN BUTTON =================

            Button {
                id: loginButton

                Layout.fillWidth: true
                Layout.preferredHeight: 54

                enabled: !root.authenticating

                text: root.authenticating
                      ? "AUTHENTICATING..."
                      : "LOGIN  ▶"

                font.family: root.pixelFont
                font.pixelSize: 17
                font.weight: Font.Bold

                onClicked: root.submitPassword()

                background: Rectangle {
                    color: root.grassDark

                    border.width: 2
                    border.color: "#172511"

                    // Minecraft block surface
                    Rectangle {
                        anchors.fill: parent

                        anchors.leftMargin: 3
                        anchors.rightMargin: 3
                        anchors.topMargin: 3
                        anchors.bottomMargin: 7

                        color: loginButton.down
                               ? root.grassDark
                               : loginButton.hovered
                                 ? root.grassLight
                                 : root.grass
                    }

                    // Top highlight
                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right

                        anchors.margins: 3

                        height: 4

                        color: "#a4cf70"
                    }

                    // Bottom block shadow
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right

                        anchors.margins: 2

                        height: 5

                        color: "#29451c"
                    }
                }

                contentItem: Text {
                    text: loginButton.text

                    color: "#ffffff"

                    font: loginButton.font

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter

                    style: Text.Outline
                    styleColor: "#29451c"
                }
            }
        }
    }

    // ================= FOOTER =================

    Text {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24

        anchors.horizontalCenter: parent.horizontalCenter

        text: "◆  RAIX SYSTEM  ◆"

        color: "#c4c5d9"

        font.family: root.pixelFont
        font.pixelSize: 12
        font.weight: Font.Bold

        style: Text.Outline
        styleColor: "#303043"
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
