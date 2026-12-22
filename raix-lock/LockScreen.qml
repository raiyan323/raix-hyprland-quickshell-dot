
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    property string statusMessage: "Sign in to continue"
    property bool authError: false
    property bool authenticating: false
    property string username: "raiyan"

    signal authenticate(string password)

    color: "#111522"

    // Background wallpaper
    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("assets/wallpaper.png")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true

        // Keep wallpaper visible
        Rectangle {
            anchors.fill: parent
            color: "#26080c19"
        }
    }

    // Very subtle background shading
    Rectangle {
        anchors.fill: parent

        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: "#16080c19"
            }
            GradientStop {
                position: 0.55
                color: "#08080c19"
            }
            GradientStop {
                position: 1.0
                color: "#30080c19"
            }
        }
    }

    // Clock
    ColumnLayout {
        anchors.top: parent.top
        anchors.topMargin: Math.max(55, parent.height * 0.075)
        anchors.horizontalCenter: parent.horizontalCenter

        spacing: 5

        Text {
            id: clock

            Layout.alignment: Qt.AlignHCenter

            text: Qt.formatDateTime(new Date(), "hh:mm")

            color: "#e8e9f3"
            font.pixelSize: 58
            font.weight: Font.Light
            font.family: "Inter"
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 16

            Rectangle {
                width: 48
                height: 1
                color: "#a9adbd"
            }

            Text {
                id: dateLabel

                text: Qt.formatDateTime(
                    new Date(),
                    "ddd, MMM dd, yyyy"
                )

                color: "#c1c5d4"
                font.pixelSize: 15
                font.family: "Inter"
            }

            Rectangle {
                width: 48
                height: 1
                color: "#a9adbd"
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

    // Login content
    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 55

        width: Math.min(parent.width - 48, 390)
        spacing: 13

        // Cat avatar
        Rectangle {
            Layout.alignment: Qt.AlignHCenter

            width: 100
            height: 100
            radius: 50

            color: "#8994b3"

            Text {
                anchors.centerIn: parent

                text: "🐈‍⬛"
                font.pixelSize: 54
            }
        }

        Item {
            Layout.preferredHeight: 4
        }

        // Welcome title
        Text {
            Layout.fillWidth: true

            text: "Welcome Back"

            color: "#e8eaf4"
            font.pixelSize: 22
            font.weight: Font.DemiBold
            font.family: "JetBrainsMono Nerd Font"

            horizontalAlignment: Text.AlignHCenter
        }

        // Subtitle with separator lines
        RowLayout {
            Layout.fillWidth: true
            spacing: 13

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#8c93a8"
            }

            Text {
                text: root.statusMessage

                color: root.authError
                    ? "#ff9aa8"
                    : "#aeb5c8"

                font.pixelSize: 12
                font.family: "Inter"
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#8c93a8"
            }
        }

        Item {
            Layout.preferredHeight: 8
        }

        // Username display
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 53

            radius: 18
            color: "#301b2030"
            border.width: 1
            border.color: "#667b849c"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18
                spacing: 15

                Text {
                    text: "♟"
                    color: "#aeb8cf"
                    font.pixelSize: 23
                }

                Text {
                    Layout.fillWidth: true

                    text: root.username
                    color: "#b9bfd0"
                    font.pixelSize: 15
                    font.family: "Inter"
                }
            }
        }

        // Password field
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 53

            radius: 18
            color: "#301b2030"
            border.width: passwordField.activeFocus ? 1 : 1
            border.color: passwordField.activeFocus
                ? "#aab6d5"
                : "#667b849c"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 17
                anchors.rightMargin: 12
                spacing: 12

                Text {
                    text: "●"
                    color: "#aeb8cf"
                    font.pixelSize: 17
                }

                TextField {
                    id: passwordField

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    placeholderText: "Password"
                    placeholderTextColor: "#858da2"

                    color: "#edf0fa"
                    font.pixelSize: 15
                    font.family: "Inter"

                    echoMode: showPassword.checked
                        ? TextInput.Normal
                        : TextInput.Password

                    passwordCharacter: "●"

                    background: Item {}

                    enabled: !root.authenticating

                    onAccepted: submitPassword()
                }

                // Eye icon button
                ToolButton {
                    id: showPassword

                    Layout.preferredWidth: 35
                    Layout.preferredHeight: 40

                    checkable: true
                    checked: false

                    text: checked ? "◉" : "◎"

                    font.pixelSize: 21
                    palette.buttonText: "#aeb8cf"

                    background: Item {}

                    onPressed: {
                        // Keep focus in password input
                    }

                    onClicked: passwordField.forceActiveFocus()

                    ToolTip.visible: hovered
                    ToolTip.text: checked
                        ? "Hide password"
                        : "Show password"
                }
            }
        }

        // Login button
        Button {
            Layout.fillWidth: true
            Layout.preferredHeight: 53

            text: root.authenticating
                ? "Authenticating..."
                : "Login  →"

            enabled: !root.authenticating

            onClicked: submitPassword()

            background: Rectangle {
                radius: 17

                color: parent.down
                    ? "#8993b1"
                    : parent.hovered
                        ? "#c0c8e0"
                        : "#aab3ce"

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }
            }

            contentItem: Text {
                text: parent.text

                color: "#111725"
                font.pixelSize: 16
                font.weight: Font.DemiBold
                font.family: "Inter"

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Submit password
    function submitPassword() {
        if (root.authenticating || passwordField.text.length === 0)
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
