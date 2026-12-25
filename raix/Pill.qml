import QtQuick

Rectangle {
    id: pill
    property string label
    property bool current: false
    signal activated()
    implicitWidth: 104; implicitHeight: 28; radius: 14
    color: current || mouse.containsMouse ? "#26ffffff" : "#14ffffff"
    Txt { anchors.centerIn: parent; text: pill.label; font.pixelSize: 12 }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pill.activated() }
}