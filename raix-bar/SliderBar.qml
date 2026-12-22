import QtQuick

Item {
    id: slider

    property real value: 0
    property color activeColor: "#a9bce8"
    property color trackColor: "#3c4659"

    signal moved(real v)

    implicitHeight: 28

    function updateValue(x) {
        const span = Math.max(1, width - 18)
        moved(Math.max(0, Math.min(1, (x - 9) / span)))
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 9
        radius: 5
        color: slider.trackColor

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, slider.value))
            height: parent.height
            radius: 5
            color: slider.activeColor
        }
    }

    Rectangle {
        width: 18
        height: 18
        radius: 9
        x: Math.max(0, slider.width - width) *
           Math.max(0, Math.min(1, slider.value))
        anchors.verticalCenter: parent.verticalCenter
        color: "#e5eaf5"
        border.width: 2
        border.color: slider.activeColor
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        onPressed: function(mouse) {
            slider.updateValue(mouse.x)
        }

        onPositionChanged: function(mouse) {
            if (pressed) slider.updateValue(mouse.x)
        }
    }
}