import QtQuick
import QtQuick.Layouts

Rectangle {
    id: tile

    property string symbol: ""
    property string label: ""
    property bool checked: false

    property color activeColor: "#a9bce8"
    property color surfaceColor: "#252d3b"
    property color hoverColor: "#354052"
    property color textColor: "#e5eaf5"

    signal toggled()

    radius: 18
    color: checked ? activeColor :
           mouse.containsMouse ? hoverColor : surfaceColor

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        Text {
            text: tile.symbol
            color: tile.checked ? "#192033" : tile.textColor
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 23
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: tile.label
                elide: Text.ElideRight
                color: tile.checked ? "#192033" : tile.textColor
                font.family: "Inter"
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            Text {
                text: tile.checked ? "Enabled" : "Disabled"
                color: tile.checked ? "#35405a" : "#a0acc2"
                font.family: "Inter"
                font.pixelSize: 11
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.toggled()
    }
}