import QtQuick
import QtQuick.Layouts

Rectangle {
    id: power

    property string symbol: ""
    property string label: ""
    property color surfaceColor: "#252d3b"
    property color hoverColor: "#354052"
    property color textColor: "#e5eaf5"

    signal triggered()

    Layout.fillWidth: true
    Layout.preferredHeight: 62

    radius: 16
    color: mouse.containsMouse ? hoverColor : surfaceColor

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Column {
        anchors.centerIn: parent
        spacing: 3

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: power.symbol !== ""
            text: power.symbol
            color: power.textColor
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 22
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: power.label
            color: power.textColor
            font.family: "Inter"
            font.pixelSize: 11
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: power.triggered()
    }
}