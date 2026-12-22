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

    // ================= THEME =================

    readonly property color accent: "#b8c5e0"
    readonly property color accentHover: "#d4dff5"

    readonly property color textColor: "#f1f3fa"
    readonly property color muted: "#aeb7cb"

    readonly property color inputColor: "#c01a2030"
    readonly property color borderColor: "#64718b"

    readonly property color errorColor: "#ff929e"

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
        color: "#380a101b"
    }

    // ================= CLOCK =================

 PixelClock {
    id: loginClock

    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top
    anchors.topMargin: 75

    pixelSize: 14
    lineWidth: 120

    pixelColor: "#e0d1ff"
    shadowColor: "#483462"
    lineColor: "#b49ade"

    showSeconds: false
}

Text {
    id: loginDate

    anchors.top: loginClock.bottom
    anchors.topMargin: 20
    anchors.horizontalCenter: loginClock.horizontalCenter

    text: Qt.formatDate(
        loginClock.currentTime,
        "dddd, MMMM dd"
    )

    color: "#d6c9ed"

    font.family: "Inter"
    font.pixelSize: 19
    font.letterSpacing: 3
    font.weight: Font.Medium
}



    // ================= LOGIN AREA =================
    // No background card

    ColumnLayout {
        id: loginContent

        anchors.centerIn: parent
        anchors.verticalCenterOffset: 65

        width: Math.max(0, Math.min(340, root.width - 48))

        spacing: 12

        // ================= CIRCULAR AVATAR =================

       // ================= CIRCULAR AVATAR =================

Item {
    id: avatar

    Layout.alignment: Qt.AlignHCenter
    Layout.preferredWidth: 120
    Layout.preferredHeight: 120

    // Outer border
    Rectangle {
        anchors.fill: parent
        radius: width / 2

        color: "#30394d"

        border.width: 2
        border.color: root.accent
    }

    // Circular image container
    Item {
        id: avatarContainer

        anchors.fill: parent
        anchors.margins: 6

        layer.enabled: true

        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: avatarMask
        }

        Image {
            id: avatarImage

            anchors.fill: parent

            source: Qt.resolvedUrl("assets/avater.png")

            fillMode: Image.PreserveAspectCrop

            smooth: true
            mipmap: true
            asynchronous: true
        }
    }

    // Circular overflow mask
    Item {
        id: avatarMask

        anchors.fill: avatarContainer

        layer.enabled: true
        visible: false

        Rectangle {
            anchors.fill: parent

            radius: width / 2
            color: "white"
            antialiasing: true
        }
    }

    // Inner border
    Rectangle {
        anchors.fill: avatarContainer

        radius: width / 2
        color: "transparent"

        border.width: 1
        border.color: "#8090ac"

        antialiasing: true
    }
}

        // ================= USERNAME =================

        Text {
            Layout.fillWidth: true

            text: root.username

            color: root.textColor

            font.family: root.mainFont
            font.pixelSize: 28
            font.weight: Font.DemiBold

            horizontalAlignment: Text.AlignHCenter

            style: Text.Outline
            styleColor: "#35000000"
        }

        // ================= STATUS =================

        Text {
            Layout.fillWidth: true

            text: root.statusMessage

            color: root.authError
                   ? root.errorColor
                   : root.muted

            font.family: root.mainFont
            font.pixelSize: 13

            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap

            style: Text.Outline
            styleColor: "#30000000"
        }

        Item {
            Layout.preferredHeight: 8
        }

        // ================= PASSWORD FIELD =================

        Rectangle {
            id: passwordContainer

            Layout.fillWidth: true
            Layout.preferredHeight: 54

            radius: 18
            color: root.inputColor

            border.width: 1

            border.color: {
                if (root.authError)
                    return root.errorColor

                if (passwordField.activeFocus)
                    return root.accent

                return root.borderColor
            }

            Behavior on border.color {
                ColorAnimation {
                    duration: 150
                }
            }

            RowLayout {
                anchors.fill: parent

                anchors.leftMargin: 16
                anchors.rightMargin: 10

                spacing: 10

                // ================= LOCK ICON =================

                Item {
                    Layout.preferredWidth: 20
                    Layout.preferredHeight: 22

                    Rectangle {
                        width: 12
                        height: 12

                        anchors.top: parent.top
                        anchors.horizontalCenter: parent.horizontalCenter

                        radius: 4

                        color: "transparent"

                        border.width: 2
                        border.color: root.accent
                    }

                    Rectangle {
                        width: 18
                        height: 13

                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter

                        radius: 3
                        color: root.accent

                        Rectangle {
                            width: 3
                            height: 5

                            anchors.centerIn: parent

                            radius: 1
                            color: "#30394d"
                        }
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

                    font.family: root.mainFont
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

                // ================= EYE BUTTON =================

                ToolButton {
                    id: showPassword

                    Layout.preferredWidth: 38
                    Layout.preferredHeight: 38

                    checkable: true
                    checked: false

                    enabled: !root.authenticating

                    focusPolicy: Qt.NoFocus

                    Accessible.name: checked
                                     ? "Hide password"
                                     : "Show password"

                    background: Rectangle {
                        radius: 12

                        color: showPassword.down
                               ? "#55617a"
                               : showPassword.hovered
                                 ? "#404b62"
                                 : "transparent"

                        Behavior on color {
                            ColorAnimation {
                                duration: 150
                            }
                        }
                    }

                    contentItem: Item {

                        // Eye icon

                        Canvas {
                            id: eyeIcon

                            anchors.centerIn: parent

                            width: 24
                            height: 24

                            property bool opened: showPassword.checked

                            onOpenedChanged: requestPaint()

                            onPaint: {
                                const ctx = getContext("2d")

                                ctx.clearRect(0, 0, width, height)

                                ctx.strokeStyle = root.accent
                                ctx.lineWidth = 1.8
                                ctx.lineCap = "round"
                                ctx.lineJoin = "round"

                                // Eye outline

                                ctx.beginPath()
                                ctx.moveTo(2, 12)

                                ctx.bezierCurveTo(
                                    6, 5, 18, 5, 22, 12
                                )

                                ctx.bezierCurveTo(
                                    18, 19, 6, 19, 2, 12
                                )

                                ctx.closePath()
                                ctx.stroke()

                                // Eye pupil

                                ctx.beginPath()

                                ctx.arc(
                                    12, 12, 3,
                                    0, Math.PI * 2
                                )

                                ctx.stroke()

                                // Eye-off slash

                                if (!opened) {
                                    ctx.beginPath()
                                    ctx.moveTo(3, 3)
                                    ctx.lineTo(21, 21)
                                    ctx.stroke()
                                }
                            }
                        }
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
            Layout.preferredHeight: 52

            enabled: !root.authenticating

            text: root.authenticating
                  ? "Signing in..."
                  : "Sign in  →"

            background: Rectangle {
                radius: 17

                color: loginButton.down
                       ? "#96a6c3"
                       : loginButton.hovered
                         ? root.accentHover
                         : root.accent

                opacity: loginButton.enabled ? 1 : 0.65

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }
            }

            contentItem: Text {
                text: loginButton.text

                color: "#202839"

                font.family: root.mainFont
                font.pixelSize: 16
                font.weight: Font.DemiBold

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            onClicked: root.submitPassword()
        }
    }

    // ================= FOOTER =================

    RowLayout {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter

        spacing: 8

        Rectangle {
            Layout.preferredWidth: 5
            Layout.preferredHeight: 5

            color: root.accent
        }

        Text {
            text: "RAIX  •  SYSTEM"

            color: root.textColor

            font.family: root.monoFont
            font.pixelSize: 11
            font.weight: Font.Medium

            style: Text.Outline
            styleColor: "#40000000"
        }

        Rectangle {
            Layout.preferredWidth: 5
            Layout.preferredHeight: 5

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