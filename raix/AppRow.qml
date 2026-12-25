import QtQuick
import QtQuick.Layouts

Rectangle {
    id: row
    property var app
    property string description
    property bool current: false
    signal activated()
    radius: 14
    color: current ? "#26ffffff" : mouse.containsMouse ? "#16ffffff" : "transparent"
    Behavior on color { ColorAnimation { duration: 150 } }
    RowLayout {
        anchors.fill: parent; anchors.margins: 7; spacing: 12
        AppIcon { Layout.preferredWidth: 34; Layout.preferredHeight: 34; app: row.app }
        ColumnLayout {
            spacing: 2
            Txt { Layout.fillWidth: true; text: row.app ? row.app.name : "" }
            Txt { Layout.fillWidth: true; text: row.description; color: "#CCCCCC"; font.pixelSize: 11 }
        }
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: row.activated() }
}