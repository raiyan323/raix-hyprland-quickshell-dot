import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    width: 32
    height: 32

    property bool wifiEnabled: false
    property string connectedName: ""
    property var networks: []
    property string statusMessage: ""
    property bool connecting: false
    property bool passwordMode: false
    property string selectedNetwork: ""

    readonly property bool opened: popup.visible

    readonly property string iconFont: "JetBrainsMono Nerd Font"
    readonly property string textFont: "Inter"

    // ================= THEME =================

    readonly property color background: "#f21b202c"
    readonly property color surface: "#252d3b"
    readonly property color hoverColor: "#303b4c"
    readonly property color accent: "#a9bce8"
    readonly property color textColor: "#e5eaf5"
    readonly property color subText: "#a0acc2"
    readonly property color borderColor: "#354052"

    readonly property string wifiIcon:
        !wifiEnabled ? "󰖪" : "󰖩"

    // ================= FUNCTIONS =================

    function closePopup() {
        popup.visible = false
    }

    function togglePopup() {
        if (popup.visible) {
            closePopup()
        } else {
            passwordMode = false
            selectedNetwork = ""
            popup.visible = true

            if (wifiEnabled)
                refreshNetworks()
        }
    }

    function toggleWifi() {
        if (radioProcess.running)
            return

        radioProcess.command = [
            "nmcli",
            "radio",
            "wifi",
            wifiEnabled ? "off" : "on"
        ]

        radioProcess.running = true
    }

    function refreshNetworks() {
        if (wifiEnabled && !networkProcess.running)
            networkProcess.running = true
    }

    function connectNetwork(ssid, secured) {
        if (connecting || ssid === connectedName)
            return

        if (secured) {
            selectedNetwork = ssid
            passwordInput.text = ""
            passwordMode = true
            passwordInput.forceActiveFocus()
        } else {
            startConnection(ssid, "")
        }
    }

    function startConnection(ssid, password) {
        if (connecting || connectProcess.running)
            return

        connecting = true
        statusMessage = "Connecting..."

        let args = [
            "nmcli",
            "--wait", "25",
            "device", "wifi", "connect", ssid
        ]

        if (password !== "")
            args.push("password", password)

        connectProcess.command = args
        connectProcess.running = true

        passwordInput.text = ""
        passwordMode = false
        selectedNetwork = ""
    }

    function signalIcon(strength) {
        if (strength >= 75)
            return "󰤨"

        if (strength >= 50)
            return "󰤥"

        if (strength >= 25)
            return "󰤢"

        return "󰤟"
    }

    // ================= WIFI RADIO =================

    Process {
        id: radioProcess

        onExited: {
            if (!stateProcess.running)
                stateProcess.running = true
        }
    }

    Process {
        id: stateProcess

        command: ["nmcli", "radio", "wifi"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.wifiEnabled =
                    text.trim() === "enabled"

                if (!root.wifiEnabled) {
                    root.connectedName = ""
                    root.networks = []
                    root.passwordMode = false
                    passwordInput.text = ""
                } else {
                    root.refreshNetworks()
                }
            }
        }
    }

    // ================= NETWORK LIST =================

    Process {
        id: networkProcess

        command: [
            "nmcli",
            "-t",
            "--escape", "no",
            "-f", "IN-USE,SIGNAL,SECURITY,SSID",
            "device", "wifi", "list",
            "--rescan", "no"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.wifiEnabled)
                    return

                let lines = text.trim().split("\n")
                let result = []
                let active = ""
                let seen = {}

                for (let i = 0; i < lines.length; i++) {
                    let parts = lines[i].split(":")

                    if (parts.length < 4)
                        continue

                    let inUse = parts[0].trim() === "*"
                    let signal = Number(parts[1])
                    let security = parts[2].trim()
                    let ssid = parts.slice(3).join(":").trim()

                    if (ssid === "")
                        continue

                    if (inUse)
                        active = ssid

                    if (seen[ssid])
                        continue

                    seen[ssid] = true

                    result.push({
                        name: ssid,
                        signal: signal,
                        secured: security !== "" &&
                                 security !== "--",
                        active: inUse
                    })
                }

                result.sort(function(a, b) {
                    if (a.active !== b.active)
                        return a.active ? -1 : 1

                    return b.signal - a.signal
                })

                root.connectedName = active
                root.networks = result
            }
        }
    }

    // ================= CONNECTION =================

    Process {
        id: connectProcess

        onExited: (exitCode, exitStatus) => {
            root.connecting = false

            root.statusMessage = exitCode === 0
                ? "Connected successfully"
                : "Connection failed"

            root.refreshNetworks()
            messageTimer.restart()
        }
    }

    Timer {
        id: messageTimer

        interval: 4000
        repeat: false

        onTriggered: root.statusMessage = ""
    }

    Timer {
        interval: 5000
        running: true
        repeat: true

        onTriggered: {
            if (!stateProcess.running)
                stateProcess.running = true
        }
    }

    // ================= BAR BUTTON =================

    Rectangle {
        anchors.fill: parent
        radius: 10

        color: root.opened
            ? root.hoverColor
            : barMouse.containsMouse
              ? Qt.rgba(1, 1, 1, 0.06)
              : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }

        Text {
            anchors.centerIn: parent

            text: root.wifiIcon

            color: root.wifiEnabled
                ? root.textColor
                : "#808899"

            font.family: root.iconFont
            font.pixelSize: 19
        }

        MouseArea {
            id: barMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: root.togglePopup()
        }
    }

    // ================= WIFI POPUP =================

    PopupWindow {
        id: popup

        // Popup controls its own visibility.
        // No separate opened state.

        visible: false

        anchor.item: root
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left

        grabFocus: true

        implicitWidth: 340
        implicitHeight: root.passwordMode ? 190 : 380

        color: "transparent"

        // IMPORTANT: Reset state when popup closes.

        onVisibleChanged: {
            if (!visible) {
                root.passwordMode = false
                root.selectedNetwork = ""
                passwordInput.text = ""
            }
        }

        Rectangle {
            anchors.fill: parent

            radius: 22
            color: root.background

            border.width: 1
            border.color: root.borderColor

            // ================= MAIN WIFI PAGE =================

            Item {
                anchors.fill: parent
                visible: !root.passwordMode

                // HEADER ICON

                Rectangle {
                    x: 16
                    y: 16

                    width: 44
                    height: 44
                    radius: 14

                    color: root.wifiEnabled
                        ? "#354563"
                        : root.surface

                    Text {
                        anchors.centerIn: parent

                        text: root.wifiIcon
                        color: root.accent

                        font.family: root.iconFont
                        font.pixelSize: 24
                    }
                }

                // HEADER TEXT

                Column {
                    x: 72
                    y: 18
                    spacing: 3

                    Text {
                        text: "Wi-Fi"
                        color: root.textColor

                        font.family: root.textFont
                        font.pixelSize: 17
                        font.bold: true
                    }

                    Text {
                        width: 155
                        elide: Text.ElideRight

                        text: !root.wifiEnabled
                            ? "Disabled"
                            : root.connectedName !== ""
                              ? root.connectedName
                              : "Not connected"

                        color: root.subText

                        font.family: root.textFont
                        font.pixelSize: 12
                    }
                }

                // ================= WIFI SWITCH =================

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 16

                    y: 25

                    width: 46
                    height: 26
                    radius: 13

                    color: root.wifiEnabled
                        ? root.accent
                        : "#515a6b"

                    Behavior on color {
                        ColorAnimation {
                            duration: 180
                        }
                    }

                    Rectangle {
                        width: 20
                        height: 20
                        radius: 10

                        x: root.wifiEnabled ? 23 : 3

                        anchors.verticalCenter: parent.verticalCenter

                        color: root.wifiEnabled
                            ? "#202735"
                            : "#e5eaf5"

                        Behavior on x {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -5

                        cursorShape: Qt.PointingHandCursor

                        onClicked: root.toggleWifi()
                    }
                }

                // ================= DIVIDER =================

                Rectangle {
                    x: 16
                    y: 76

                    width: parent.width - 32
                    height: 1

                    color: root.borderColor
                }

                // ================= NETWORK HEADER =================

                Text {
                    x: 18
                    y: 90

                    text: "Available networks"
                    color: root.subText

                    font.family: root.textFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }

                // ================= REFRESH BUTTON =================

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 16

                    y: 83

                    width: 32
                    height: 32
                    radius: 10

                    visible: root.wifiEnabled

                    color: refreshMouse.containsMouse
                        ? root.hoverColor
                        : root.surface

                    Text {
                        anchors.centerIn: parent

                        text: "󰑐"
                        color: root.accent

                        font.family: root.iconFont
                        font.pixelSize: 17
                    }

                    MouseArea {
                        id: refreshMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: root.refreshNetworks()
                    }
                }

                // ================= NETWORK LIST =================

                Flickable {
                    id: networkList

                    x: 12
                    y: 122

                    width: parent.width - 24
                    height: parent.height - 160

                    clip: true
                    visible: root.wifiEnabled

                    contentWidth: width
                    contentHeight: networkColumn.height

                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: networkColumn

                        width: networkList.width
                        spacing: 5

                        Repeater {
                            model: root.networks

                            delegate: Rectangle {
                                id: networkItem

                                required property var modelData

                                width: networkColumn.width
                                height: 54
                                radius: 13

                                color: modelData.active
                                    ? "#354563"
                                    : networkMouse.containsMouse
                                      ? root.hoverColor
                                      : root.surface

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 140
                                    }
                                }

                                Text {
                                    x: 12

                                    anchors.verticalCenter:
                                        parent.verticalCenter

                                    text: root.signalIcon(
                                        networkItem.modelData.signal
                                    )

                                    color: root.accent

                                    font.family: root.iconFont
                                    font.pixelSize: 21
                                }

                                Column {
                                    x: 44

                                    anchors.verticalCenter:
                                        parent.verticalCenter

                                    width: parent.width - 90
                                    spacing: 2

                                    Text {
                                        width: parent.width
                                        elide: Text.ElideRight

                                        text: networkItem.modelData.name
                                        color: root.textColor

                                        font.family: root.textFont
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                    }

                                    Text {
                                        text: networkItem.modelData.active
                                            ? "Connected"
                                            : networkItem.modelData.secured
                                              ? "Secured"
                                              : "Open network"

                                        color: networkItem.modelData.active
                                            ? root.accent
                                            : root.subText

                                        font.family: root.textFont
                                        font.pixelSize: 11
                                    }
                                }

                                Text {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12

                                    anchors.verticalCenter:
                                        parent.verticalCenter

                                    text: networkItem.modelData.active
                                        ? "󰄬"
                                        : networkItem.modelData.secured
                                          ? "󰌾"
                                          : ""

                                    color: root.accent

                                    font.family: root.iconFont
                                    font.pixelSize: 16
                                }

                                MouseArea {
                                    id: networkMouse

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor

                                    onClicked: {
                                        root.connectNetwork(
                                            networkItem.modelData.name,
                                            networkItem.modelData.secured
                                        )
                                    }
                                }
                            }
                        }
                    }
                }

                // ================= EMPTY STATE =================

                Column {
                    anchors.centerIn: parent
                    spacing: 8

                    visible: !root.wifiEnabled ||
                             root.networks.length === 0

                    Text {
                        anchors.horizontalCenter:
                            parent.horizontalCenter

                        text: root.wifiEnabled
                            ? "󰤭"
                            : "󰖪"

                        color: root.subText

                        font.family: root.iconFont
                        font.pixelSize: 36
                    }

                    Text {
                        anchors.horizontalCenter:
                            parent.horizontalCenter

                        text: root.wifiEnabled
                            ? "No networks found"
                            : "Wi-Fi is disabled"

                        color: root.subText

                        font.family: root.textFont
                        font.pixelSize: 14
                    }
                }

                // ================= STATUS =================

                Text {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    anchors.horizontalCenter: parent.horizontalCenter

                    text: root.statusMessage
                    color: root.accent

                    font.family: root.textFont
                    font.pixelSize: 12
                }
            }

            // ================= PASSWORD PAGE =================
            // Same popup, no second focus-grabbing window.

            Item {
                anchors.fill: parent
                visible: root.passwordMode

                Text {
                    x: 18
                    y: 16

                    text: "Connect to Wi-Fi"
                    color: root.textColor

                    font.family: root.textFont
                    font.pixelSize: 17
                    font.bold: true
                }

                Text {
                    x: 18
                    y: 43

                    width: parent.width - 36
                    elide: Text.ElideRight

                    text: root.selectedNetwork
                    color: root.subText

                    font.family: root.textFont
                    font.pixelSize: 13
                }

                Rectangle {
                    x: 16
                    y: 72

                    width: parent.width - 32
                    height: 42
                    radius: 12

                    color: root.surface
                    border.width: 1
                    border.color: passwordInput.activeFocus
                        ? root.accent
                        : root.borderColor

                    TextInput {
                        id: passwordInput

                        anchors.fill: parent
                        anchors.margins: 12

                        color: root.textColor

                        font.family: root.textFont
                        font.pixelSize: 14

                        echoMode: TextInput.Password
                        clip: true

                        Text {
                            anchors.fill: parent

                            text: "Wi-Fi password"
                            color: root.subText
                            font: passwordInput.font

                            visible: passwordInput.text.length === 0
                        }

                        Keys.onReturnPressed: {
                            if (text.length > 0) {
                                root.startConnection(
                                    root.selectedNetwork,
                                    text
                                )
                            }
                        }

                        Keys.onEscapePressed: {
                            passwordInput.text = ""
                            root.passwordMode = false
                            root.selectedNetwork = ""
                        }
                    }
                }

                Row {
                    x: 16
                    y: 130
                    spacing: 8

                    Rectangle {
                        width: 146
                        height: 42
                        radius: 12

                        color: cancelMouse.containsMouse
                            ? root.hoverColor
                            : root.surface

                        Text {
                            anchors.centerIn: parent

                            text: "Cancel"
                            color: root.textColor

                            font.family: root.textFont
                            font.pixelSize: 14
                        }

                        MouseArea {
                            id: cancelMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                passwordInput.text = ""
                                root.passwordMode = false
                                root.selectedNetwork = ""
                            }
                        }
                    }

                    Rectangle {
                        width: 154
                        height: 42
                        radius: 12

                        color: root.accent

                        Text {
                            anchors.centerIn: parent

                            text: "Connect"
                            color: "#202735"

                            font.family: root.textFont
                            font.pixelSize: 14
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                if (passwordInput.text.length > 0) {
                                    root.startConnection(
                                        root.selectedNetwork,
                                        passwordInput.text
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}