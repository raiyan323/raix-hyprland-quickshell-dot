
import QtQuick

Text {
    id: root

    color: "#FFFFFF"
    font.family: "JetBrainsMono Nerd Font"
    font.pixelSize: 13

    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering

    property color textColor: "#FFFFFF"
    property int textSize: 13
    property string textFont: "JetBrainsMono Nerd Font"
}
