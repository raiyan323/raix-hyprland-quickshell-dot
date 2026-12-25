pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property alias d: data
    readonly property color glass: Qt.alpha(data.tint, data.barOpacity)
    readonly property color panel: Qt.alpha(data.tint, data.launcherOpacity)
    readonly property color popup: Qt.alpha(data.popupColor, data.popupOpacity)
    readonly property color fg: data.textColor
    readonly property color muted: Qt.alpha(data.textColor, 0.75)
    readonly property color line: Qt.alpha(data.textColor, 0.25)
    readonly property color active: Qt.alpha(data.accent, 0.18)
    readonly property string font: data.fontFamily

    function reset() {
        const def = { tint: "#ffffff", textColor: "#ffffff", accent: "#ffffff", popupColor: "#1a1a1a",
            barOpacity: 0.08, launcherOpacity: 0.08, popupOpacity: 0.8, fontFamily: "JetBrainsMono Nerd Font",
            fontSize: 14, barHeight: 36, barTop: 2, radius: 26, launcherWidth: 680, launcherHeight: 610 }
        for (const key in def) data[key] = def[key]
    }

    FileView {
        path: Quickshell.env("HOME") + "/.config/raix/theme.json"
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: data
            property string tint: "#ffffff"
            property string textColor: "#ffffff"
            property string accent: "#ffffff"
            property string popupColor: "#1a1a1a"
            property real barOpacity: 0.08
            property real launcherOpacity: 0.08
            property real popupOpacity: 0.8
            property string fontFamily: "JetBrainsMono Nerd Font"
            property int fontSize: 14
            property int barHeight: 36
            property int barTop: 2
            property int radius: 26
            property int launcherWidth: 680
            property int launcherHeight: 610
        }
    }
}