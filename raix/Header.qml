import QtQuick
import QtQuick.Layouts

RowLayout {
    id: header
    property string title
    spacing: 10
    Rectangle { implicitWidth: 1; implicitHeight: 16; color: "#40FFFFFF" }
    Txt { text: header.title; font.pixelSize: 14; font.weight: Font.DemiBold }
    Item { Layout.fillWidth: true }
}