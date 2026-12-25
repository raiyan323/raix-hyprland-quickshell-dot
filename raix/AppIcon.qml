import QtQuick
import Quickshell

Item {
    id: box
    property var app: null
    readonly property string resolved: find(app)
    function find(a) {
        if (!a) return ""
        const raw = String(a.icon || "").trim()
        if (raw.startsWith("file://") || raw.startsWith("image://")) return raw
        if (raw.startsWith("/")) return "file://" + raw
        const id = String(a.id || "").replace(/\.desktop$/, "")
        const names = [raw, raw.replace(/\.(png|svg|xpm)$/i, ""), raw.toLowerCase(),
                       id, id.toLowerCase(), String(a.startupClass || "").toLowerCase()]
        for (const n of names) {
            if (!n) continue
            const path = Quickshell.iconPath(n, true)
            if (path) return path
        }
        return Quickshell.iconPath("application-x-executable", true)
    }
    Image {
        id: img
        anchors.fill: parent
        source: box.resolved
        sourceSize: Qt.size(96, 96)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        mipmap: true
    }
    Rectangle {
        anchors.fill: parent
        visible: box.resolved === "" || img.status === Image.Error
        radius: 10
        color: "#26ffffff"
        Txt {
            anchors.centerIn: parent
            text: box.app ? String(box.app.name).charAt(0).toUpperCase() : "?"
            font.pixelSize: 17
            font.bold: true
        }
    }
}