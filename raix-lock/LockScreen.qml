import QtQuick
import Quickshell
import Quickshell.Widgets

Rectangle {
    id: screen

    property string statusMessage: ""
    property bool authError: false
    property bool authenticating: false
    property bool blocked: false
    property int failures: 0
    signal authenticate(string password)

    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property color ink: "#e8eafa"
    readonly property color dim: "#9da2bd"
    readonly property color edge: "#40b4baeb"
    readonly property color accent: "#b9c0f5"
    readonly property string user: Quickshell.env("USER") || "user"
    readonly property string assets: "file://" + Quickshell.shellDir + "/assets/"
    property bool reveal: false
    property string armed: ""

    color: "#0f1020"

    function submit() {
        if (authenticating || blocked || input.text.length === 0)
            return
        const password = input.text
        input.clear()
        reveal = false
        authenticate(password)
    }

    // Power actions need two clicks
    function power(name, command) {
        if (armed === name) {
            armed = ""
            Quickshell.execDetached(command)
        } else {
            armed = name
            disarm.restart()
        }
        input.forceActiveFocus()
    }

    onFailuresChanged: shake.restart()

    Timer { id: disarm; interval: 3000; onTriggered: screen.armed = "" }
    SystemClock { id: clock; precision: SystemClock.Minutes }

    Image {
        anchors.fill: parent
        source: screen.assets + "wallpaper.png"
        fillMode: Image.PreserveAspectCrop
    }

    MouseArea { anchors.fill: parent; onClicked: input.forceActiveFocus() }

    Item {
        width: 1672
        height: 941
        anchors.centerIn: parent
        scale: Math.min(screen.width / width, screen.height / height)

        NumberAnimation on opacity { from: 0; to: 1; duration: 700; easing.type: Easing.OutCubic }

        Label { x: 1454; y: 42; text: "▲▲  |  Raix OS"; font.pixelSize: 20; color: screen.dim }

        // ===== CLOCK =====
        PixelClock {
            y: 148
            anchors.horizontalCenter: parent.horizontalCenter
            time: Qt.formatDateTime(clock.date, "HH:mm")
            tint: screen.ink
        }

        Row {
            y: 244
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 22
            Line { anchors.verticalCenter: parent.verticalCenter }
            Label { text: Qt.formatDateTime(clock.date, "ddd, MMM d, yyyy"); font.pixelSize: 21 }
            Line { anchors.verticalCenter: parent.verticalCenter }
        }

        // ===== CARD =====
        Rectangle {
            x: 611
            y: 356
            width: 450
            height: 390
            radius: 28
            border.color: screen.edge
            gradient: Gradient {
                GradientStop { position: 0; color: "#b31c1e36" }
                GradientStop { position: 1; color: "#b30f1020" }
            }

            Label {
                y: 80
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Raix OS"
                font.pixelSize: 30
            }

            Row {
                y: 126
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 16
                Line { anchors.verticalCenter: parent.verticalCenter }
                Label { text: "Welcome back"; font.pixelSize: 15; color: screen.dim }
                Line { anchors.verticalCenter: parent.verticalCenter }
            }

            Field {
                x: 30
                y: 172
                Label { x: 19; anchors.verticalCenter: parent.verticalCenter; text: "\uf007"; font.pixelSize: 20; color: screen.dim }
                Label { x: 60; anchors.verticalCenter: parent.verticalCenter; text: screen.user }
            }

            Field {
                id: passwordField
                x: 30
                y: 238
                border.color: screen.authError ? "#ef8792" : input.activeFocus ? screen.accent : screen.edge

                Label { x: 19; anchors.verticalCenter: parent.verticalCenter; text: "\uf023"; font.pixelSize: 20; color: screen.dim }

                TextInput {
                    id: input
                    x: 60
                    width: 274
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    color: screen.ink
                    font.family: screen.mono
                    font.pixelSize: 18
                    clip: true
                    focus: true
                    echoMode: screen.reveal ? TextInput.Normal : TextInput.Password
                    passwordMaskDelay: 0
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                    readOnly: screen.authenticating || screen.blocked
                    onAccepted: screen.submit()
                    Keys.onEscapePressed: { clear(); screen.reveal = false }
                    Component.onCompleted: forceActiveFocus()

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: input.text.length === 0
                        text: "Password"
                        color: screen.dim
                    }
                }

                Label {
                    x: 344
                    anchors.verticalCenter: parent.verticalCenter
                    text: screen.reveal ? "󰈈" : "󰈉"
                    font.pixelSize: 24
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -10
                        cursorShape: Qt.PointingHandCursor
                        onClicked: screen.reveal = !screen.reveal
                    }
                }

                SequentialAnimation {
                    id: shake
                    NumberAnimation { target: passwordField; property: "x"; to: 18; duration: 50 }
                    NumberAnimation { target: passwordField; property: "x"; to: 42; duration: 70 }
                    NumberAnimation { target: passwordField; property: "x"; to: 30; duration: 60 }
                }
            }

            Rectangle {
                x: 30
                y: 312
                width: 390
                height: 52
                radius: 16
                color: loginMouse.containsMouse ? "#c9cffa" : screen.accent
                scale: loginMouse.pressed ? 0.98 : 1
                Behavior on color { ColorAnimation { duration: 180 } }
                Behavior on scale { NumberAnimation { duration: 100 } }

                Label {
                    anchors.centerIn: parent
                    text: screen.authenticating ? "Checking..." : "Unlock  →"
                    color: "#15172a"
                    font.bold: true
                }
                MouseArea {
                    id: loginMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: screen.submit()
                }
            }
        }

        // ===== ROUND AVATAR =====
        Rectangle {
            x: 766
            y: 292
            width: 140
            height: 140
            radius: width / 2
            color: "#1b1d35"
            border.width: 2
            border.color: screen.accent

            ClippingRectangle {
                anchors.centerIn: parent
                width: 128
                height: 128
                radius: width / 2
                color: "#252844"

                Image {
                    anchors.fill: parent
                    source: screen.assets + "avatar.png"
                    sourceSize.width: 256
                    sourceSize.height: 256
                    fillMode: Image.PreserveAspectCrop
                    mipmap: true
                }
            }
        }

        Label {
            y: 764
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: screen.statusMessage
            color: screen.authError ? "#ffb0ba" : screen.dim
            font.pixelSize: 15
        }

        Label { x: 40; y: 880; text: "───   Dream • Code • Play"; font.pixelSize: 16; color: screen.dim }

        // ===== POWER =====
        Row {
            x: 1346
            y: 828
            spacing: 14

            PowerButton { name: "Restart"; icon: "󰜉"; command: ["systemctl", "reboot"] }
            PowerButton { name: "Shutdown"; icon: "󰐥"; command: ["systemctl", "poweroff"] }
            PowerButton { name: "Sleep"; icon: "󰤄"; command: ["systemctl", "suspend"] }
        }
    }

    component Label: Text {
        color: screen.ink
        font.family: screen.mono
        font.pixelSize: 18
    }

    component Line: Rectangle {
        width: 60
        height: 1
        color: "#80b4baeb"
    }

    component Field: Rectangle {
        width: 390
        height: 52
        radius: 16
        color: "#800d0e1d"
        border.color: screen.edge
        Behavior on border.color { ColorAnimation { duration: 180 } }
    }

    component PowerButton: Rectangle {
        id: button
        property string name
        property string icon
        property var command

        width: 88
        height: 76
        radius: 22
        color: powerMouse.containsMouse ? "#d92b2e4c" : "#99141528"
        border.color: screen.armed === name ? "#ef8792" : screen.edge
        Behavior on color { ColorAnimation { duration: 180 } }

        Label { y: 11; anchors.horizontalCenter: parent.horizontalCenter; text: button.icon; font.pixelSize: 27 }
        Label {
            y: 51
            anchors.horizontalCenter: parent.horizontalCenter
            text: screen.armed === button.name ? "Confirm?" : button.name
            font.pixelSize: 12
        }

        MouseArea {
            id: powerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: screen.power(button.name, button.command)
        }
    }
}