
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    implicitWidth: 36
    implicitHeight: 36

    // =====================================================
    // SETTINGS
    // =====================================================

    property string configPath:
        Quickshell.env("HOME") +
        "/.config/quickshell/raix-settings/system.json"

    property var defaults: ({
        popupBackground: "#171b22",
        popupOpacity: 0.92,
        popupSurface: "#222a34",
        popupHover: "#303b49",
        popupBorderColor: "#454d59",
        popupForeground: "#e4e8ef",
        popupMuted: "#aab2be",
        popupAccent: "#aabccc",
        popupRadius: 22,
        popupBorderWidth: 1,
        popupWidth: 360,
        popupButtonRadius: 14,
        popupButtonHeight: 62,
        popupFontFamily: "Inter",
        popupFontSize: 13,
        popupIconSize: 22
    })

    property var config: Object.assign({}, defaults)

    property color backgroundColor: "#171b22"
    property color surfaceColor: "#222a34"
    property color hoverColor: "#303b49"
    property color foregroundColor: "#e4e8ef"
    property color mutedColor: "#aab2be"
    property color accentColor: "#aabccc"
    property color borderColor: "#454d59"

    property real opacityValue: 0.92
    property int cornerRadius: 22
    property int borderWidth: 1
    property int buttonRadius: 14
    property int buttonHeight: 62
    property int popupWidth: 360
    property int fontSize: 13
    property int iconSize: 22
    property string fontFamily: "Inter"

    function applyConfig() {
        backgroundColor = config.popupBackground || defaults.popupBackground
        surfaceColor = config.popupSurface || defaults.popupSurface
        hoverColor = config.popupHover || defaults.popupHover
        foregroundColor = config.popupForeground || defaults.popupForeground
        mutedColor = config.popupMuted || defaults.popupMuted
        accentColor = config.popupAccent || defaults.popupAccent
        borderColor = config.popupBorderColor || defaults.popupBorderColor

        opacityValue = Math.max(
            0, Math.min(1, Number(config.popupOpacity ?? 0.92))
        )

        cornerRadius = Math.max(
            0, Math.min(40, Number(config.popupRadius ?? 22))
        )

        borderWidth = Math.max(
            0, Math.min(5, Number(config.popupBorderWidth ?? 1))
        )

        buttonRadius = Math.max(
            0, Math.min(30, Number(config.popupButtonRadius ?? 14))
        )

        buttonHeight = Math.max(
            40, Math.min(100, Number(config.popupButtonHeight ?? 62))
        )

        popupWidth = Math.max(
            280, Math.min(600, Number(config.popupWidth ?? 360))
        )

        fontSize = Math.max(
            9, Math.min(24, Number(config.popupFontSize ?? 13))
        )

        iconSize = Math.max(
            12, Math.min(40, Number(config.popupIconSize ?? 22))
        )

        fontFamily = config.popupFontFamily || "Inter"
    }

    FileView {
        id: settingsFile

        path: root.configPath
        watchChanges: true

        onLoaded: {
            try {
                const raw = settingsFile.text()
                const parsed = raw.trim().length > 0
                    ? JSON.parse(raw)
                    : {}

                root.config = Object.assign({}, root.defaults, parsed)
                root.applyConfig()
            } catch (error) {
                console.warn("WiFi settings error:", error)
                root.config = Object.assign({}, root.defaults)
                root.applyConfig()
            }
        }

        onFileChanged: reload()

        onLoadFailed: error => {
            console.warn("WiFi settings load failed:", error)
            root.config = Object.assign({}, root.defaults)
            root.applyConfig()
        }
    }

    // =====================================================
    // STATE
    // =====================================================

    property bool popupOpen: false
    property bool wifiEnabled: false
    property bool scanning: false
    property bool connecting: false
    property bool wifiTogglePending: false

    property string currentSsid: ""
    property string selectedSsid: ""
    property string selectedSecurity: ""
    property string password: ""
    property string statusMessage: "Ready"

    property var networks: []

    // =====================================================
    // HELPERS
    // =====================================================

    function parseNmcliLine(line) {
        let result = []
        let value = ""
        let escaped = false

        for (let i = 0; i < line.length; i++) {
            const ch = line[i]

            if (escaped) {
                value += ch
                escaped = false
            } else if (ch === "\\") {
                escaped = true
            } else if (ch === ":") {
                result.push(value)
                value = ""
            } else {
                value += ch
            }
        }

        result.push(value)
        return result
    }

    function parseNetworks(data) {
        let result = []
        const lines = data.split("\n")

        for (let i = 0; i < lines.length; i++) {
            const line = lines[i].trim()

            if (!line)
                continue

            const fields = parseNmcliLine(line)

            if (fields.length < 4)
                continue

            const inUse = fields[0] === "*"
            const ssid = fields[1]
            const signal = Number(fields[2]) || 0
            const security = fields[3]

            if (!ssid)
                continue

            let existing = result.find(n => n.ssid === ssid)

            if (existing) {
                if (signal > existing.signal) {
                    existing.signal = signal
                    existing.security = security
                    existing.inUse = inUse
                }
            } else {
                result.push({
                    ssid: ssid,
                    signal: signal,
                    security: security,
                    inUse: inUse
                })
            }
        }

        result.sort((a, b) => {
            if (a.inUse) return -1
            if (b.inUse) return 1
            return b.signal - a.signal
        })

        networks = result
    }

    function signalIcon(signal) {
        if (signal >= 75) return "󰤨"
        if (signal >= 50) return "󰤥"
        if (signal >= 25) return "󰤢"
        return "󰤟"
    }

    // =====================================================
    // WIFI STATUS
    // =====================================================

    function refreshStatus() {
        if (statusProcess.running)
            return

        statusProcess.output = ""
        statusProcess.running = true
    }

    Process {
        id: statusProcess

        property string output: ""

        command: [
            "nmcli",
            "-t",
            "-f", "WIFI",
            "general"
        ]

        stdout: SplitParser {
            onRead: data => {
                statusProcess.output += data
            }
        }

        onExited: exitCode => {
            if (exitCode === 0 && !root.wifiTogglePending) {
                root.wifiEnabled =
                    statusProcess.output.trim() === "enabled"
            }

            if (root.wifiEnabled && root.popupOpen)
                root.scanNetworks()
        }
    }

    // =====================================================
    // CURRENT CONNECTION
    // =====================================================

    function refreshConnection() {
        if (connectionStatusProcess.running)
            return

        connectionStatusProcess.output = ""
        connectionStatusProcess.running = true
    }

    Process {
        id: connectionStatusProcess

        property string output: ""

        command: [
            "nmcli",
            "-t",
            "--escape", "yes",
            "-f", "ACTIVE,SSID",
            "device", "wifi"
        ]

        stdout: SplitParser {
            onRead: data => {
                connectionStatusProcess.output += data + "\n"
            }
        }

        onExited: exitCode => {
            if (exitCode !== 0)
                return

            const lines = connectionStatusProcess.output.split("\n")

            root.currentSsid = ""

            for (let i = 0; i < lines.length; i++) {
                const fields = root.parseNmcliLine(lines[i])

                if (fields.length >= 2 && fields[0] === "yes") {
                    root.currentSsid = fields[1]
                    break
                }
            }
        }
    }

    // =====================================================
    // WIFI SCAN
    // =====================================================

    function scanNetworks() {
        if (!wifiEnabled) {
            networks = []
            statusMessage = "Wi-Fi is turned off"
            return
        }

        if (scanProcess.running)
            return

        scanning = true
        statusMessage = "Scanning networks..."

        scanProcess.output = ""
        scanProcess.running = true
    }

    Process {
        id: scanProcess

        property string output: ""

        command: [
            "nmcli",
            "-t",
            "--escape", "yes",
            "-f", "IN-USE,SSID,SIGNAL,SECURITY",
            "device", "wifi", "list",
            "--rescan", "yes"
        ]

        stdout: SplitParser {
            onRead: data => {
                scanProcess.output += data + "\n"
            }
        }

        onExited: exitCode => {
            root.scanning = false

            if (exitCode === 0) {
                root.parseNetworks(scanProcess.output)
                root.refreshConnection()

                root.statusMessage =
                    root.networks.length > 0
                        ? root.networks.length + " networks found"
                        : "No networks found"
            } else {
                root.statusMessage = "Unable to scan networks"
            }
        }
    }

    // =====================================================
    // WIFI TOGGLE
    // =====================================================

    function toggleWifi() {
        if (wifiToggleProcess.running)
            return

        const targetState = !wifiEnabled

        wifiEnabled = targetState
        wifiTogglePending = true

        statusMessage = targetState
            ? "Turning Wi-Fi on..."
            : "Turning Wi-Fi off..."

        networks = []

        wifiToggleProcess.command = [
            "nmcli",
            "radio",
            "wifi",
            targetState ? "on" : "off"
        ]

        wifiToggleProcess.running = true
    }

    Process {
        id: wifiToggleProcess

        command: ["nmcli", "radio", "wifi", "on"]

        onExited: exitCode => {
            root.wifiTogglePending = false

            if (exitCode !== 0) {
                root.statusMessage = "Unable to change Wi-Fi state"
            }

            root.refreshTimer.restart()
        }
    }

    Timer {
        id: refreshTimer

        interval: 500
        repeat: false

        onTriggered: {
            root.refreshStatus()
            root.refreshConnection()
        }
    }

    // =====================================================
    // CONNECT
    // =====================================================

    function selectNetwork(ssid, security) {
        if (connecting)
            return

        selectedSsid = ssid
        selectedSecurity = security

        if (security && security.length > 0) {
            password = ""
            passwordInput.text = ""
            passwordPage.visible = true

            Qt.callLater(function() {
                if (passwordPage.visible && root.popupOpen)
                    passwordInput.forceActiveFocus()
            })
        } else {
            connectToNetwork(ssid, "")
        }
    }

    function connectToNetwork(ssid, pass) {
        if (connecting)
            return

        connecting = true
        statusMessage = "Connecting..."

        connectProcess.output = ""

        let args = [
            "nmcli",
            "device",
            "wifi",
            "connect",
            ssid
        ]

        if (pass.length > 0) {
            args.push("password")
            args.push(pass)
        }

        connectProcess.command = args
        connectProcess.running = true
    }

    Process {
        id: connectProcess

        property string output: ""

        command: ["nmcli", "device", "wifi", "connect", ""]

        stdout: SplitParser {
            onRead: data => {
                connectProcess.output += data + "\n"
            }
        }

        stderr: SplitParser {
            onRead: data => {
                connectProcess.output += data + "\n"
            }
        }

        onExited: exitCode => {
            root.connecting = false

            if (exitCode === 0) {
                root.statusMessage = "Connected successfully"
                root.password = ""
                passwordPage.visible = false
                passwordInput.text = ""

                root.refreshTimer.restart()
                root.scanTimer.restart()
            } else {
                root.statusMessage = "Connection failed"

                Qt.callLater(function() {
                    if (root.popupOpen)
                        passwordInput.forceActiveFocus()
                })
            }
        }
    }

    Timer {
        id: scanTimer

        interval: 1200
        repeat: false

        onTriggered: {
            root.refreshConnection()
            root.scanNetworks()
        }
    }

    // =====================================================
    // POPUP
    // =====================================================

    function togglePopup() {
        popupOpen = !popupOpen

        if (popupOpen) {
            passwordPage.visible = false
            refreshStatus()
            refreshConnection()
        }
    }

    function closePopup() {
        popupOpen = false
        passwordPage.visible = false
    }

    // =====================================================
    // WIFI BUTTON
    // =====================================================

    Rectangle {
        anchors.fill: parent

        radius: 10

        color: buttonMouse.containsMouse
            ? root.hoverColor
            : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }

        Text {
            anchors.centerIn: parent

            text: root.wifiEnabled ? "󰤨" : "󰤭"

            color: root.wifiEnabled
                ? root.foregroundColor
                : root.mutedColor

            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 20
        }

        MouseArea {
            id: buttonMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: root.togglePopup()
        }
    }

    // =====================================================
    // POPUP WINDOW
    // =====================================================

    PopupWindow {
        id: popup

        visible: root.popupOpen

        anchor.item: root
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left

        grabFocus: true

        onVisibleChanged: {
            if (!visible) {
                root.popupOpen = false
                passwordPage.visible = false
            }
        }

        implicitWidth: root.popupWidth
        implicitHeight: 470

        color: "transparent"

        Rectangle {
            anchors.fill: parent

            radius: root.cornerRadius

            color: Qt.rgba(
                root.backgroundColor.r,
                root.backgroundColor.g,
                root.backgroundColor.b,
                root.opacityValue
            )

            border.width: root.borderWidth
            border.color: root.borderColor

            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16

                spacing: 12

                // HEADER

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42

                        radius: 13
                        color: root.surfaceColor

                        Text {
                            anchors.centerIn: parent
                            text: "󰤨"

                            color: root.accentColor
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: root.iconSize
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            text: "Wi-Fi"

                            color: root.foregroundColor
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize + 4
                            font.weight: Font.DemiBold
                        }

                        Text {
                            text: root.currentSsid.length > 0
                                ? root.currentSsid
                                : root.wifiEnabled
                                    ? "Wireless networks"
                                    : "Wi-Fi disabled"

                            color: root.mutedColor
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize - 1

                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    // WIFI SWITCH

                    Rectangle {
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 30

                        radius: 15

                        color: root.wifiEnabled
                            ? "#687786"
                            : root.hoverColor

                        border.width: 1
                        border.color: root.wifiEnabled
                            ? "#8796a4"
                            : root.borderColor

                        Behavior on color {
                            ColorAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }

                        Behavior on border.color {
                            ColorAnimation {
                                duration: 180
                            }
                        }

                        Rectangle {
                            width: 22
                            height: 22

                            radius: 11

                            y: 3
                            x: root.wifiEnabled ? 22 : 3

                            color: root.wifiEnabled
                                ? "#d0d7de"
                                : "#929eaa"

                            Behavior on x {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }
                            }

                            Behavior on color {
                                ColorAnimation {
                                    duration: 160
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.toggleWifi()
                        }
                    }

                    // REFRESH BUTTON

                    Rectangle {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36

                        radius: root.buttonRadius

                        color: refreshMouse.containsMouse
                            ? root.hoverColor
                            : root.surfaceColor

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }

                        Text {
                            anchors.centerIn: parent

                            text: "󰑐"

                            color: root.accentColor
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: root.iconSize
                        }

                        MouseArea {
                            id: refreshMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.scanNetworks()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: root.borderColor
                }

                // NETWORK TITLE

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "Available networks"

                        color: root.foregroundColor
                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize
                        font.weight: Font.DemiBold
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: root.networks.length + " found"

                        color: root.mutedColor
                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize - 2
                    }
                }

                // NETWORK LIST

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ListView {
                        id: networkList

                        anchors.fill: parent

                        clip: true
                        spacing: 6

                        model: root.networks

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                        }

                        delegate: Rectangle {
                            id: networkRow

                            required property var modelData

                            width: networkList.width
                            height: 58

                            radius: root.buttonRadius

                            color: networkMouse.containsMouse
                                ? root.hoverColor
                                : root.surfaceColor

                            Behavior on color {
                                ColorAnimation {
                                    duration: 120
                                }
                            }

                            border.width: modelData.inUse ? 1 : 0
                            border.color: root.accentColor

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12

                                spacing: 10

                                Text {
                                    text: root.signalIcon(modelData.signal)

                                    color: modelData.inUse
                                        ? root.accentColor
                                        : root.foregroundColor

                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: root.iconSize
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3

                                    Text {
                                        Layout.fillWidth: true

                                        text: modelData.ssid

                                        color: root.foregroundColor
                                        font.family: root.fontFamily
                                        font.pixelSize: root.fontSize

                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        text: modelData.inUse
                                            ? "Connected"
                                            : modelData.security.length > 0
                                                ? "Secured · " + modelData.signal + "%"
                                                : "Open · " + modelData.signal + "%"

                                        color: modelData.inUse
                                            ? root.accentColor
                                            : root.mutedColor

                                        font.family: root.fontFamily
                                        font.pixelSize: root.fontSize - 2
                                    }
                                }

                                Text {
                                    text: modelData.inUse
                                        ? "󰄬"
                                        : modelData.security.length > 0
                                            ? "󰌾"
                                            : ""

                                    color: root.accentColor
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: root.iconSize
                                }
                            }

                            MouseArea {
                                id: networkMouse

                                anchors.fill: parent
                                hoverEnabled: true

                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (!modelData.inUse) {
                                        root.selectNetwork(
                                            modelData.ssid,
                                            modelData.security
                                        )
                                    }
                                }
                            }
                        }
                    }

                    // EMPTY STATE

                    ColumnLayout {
                        anchors.centerIn: parent

                        visible: root.networks.length === 0
                            && !root.scanning

                        spacing: 8

                        Text {
                            Layout.alignment: Qt.AlignHCenter

                            text: root.wifiEnabled ? "󰤭" : "󰖪"

                            color: root.mutedColor
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 34
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter

                            text: root.wifiEnabled
                                ? "No networks found"
                                : "Wi-Fi is turned off"

                            color: root.mutedColor
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize
                        }
                    }

                    // SCANNING STATE

                    ColumnLayout {
                        anchors.centerIn: parent

                        visible: root.scanning
                        spacing: 8

                        BusyIndicator {
                            Layout.alignment: Qt.AlignHCenter

                            running: root.scanning
                            implicitWidth: 30
                            implicitHeight: 30
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter

                            text: "Scanning networks..."

                            color: root.mutedColor
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize
                        }
                    }
                }

                // PASSWORD PANEL

                Rectangle {
                    id: passwordPage

                    Layout.fillWidth: true
                    Layout.preferredHeight: 122

                    visible: false

                    radius: root.buttonRadius
                    color: root.surfaceColor

                    onVisibleChanged: {
                        if (visible) {
                            Qt.callLater(function() {
                                if (passwordPage.visible && root.popupOpen)
                                    passwordInput.forceActiveFocus()
                            })
                        } else {
                            passwordInput.focus = false
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10

                        spacing: 7

                        Text {
                            text: "Connect to " + root.selectedSsid

                            color: root.foregroundColor
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize

                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        TextField {
                            id: passwordInput

                            Layout.fillWidth: true
                            Layout.preferredHeight: 34

                            focus: passwordPage.visible
                            activeFocusOnTab: true

                            placeholderText: "Enter password"
                            echoMode: TextInput.Password
                            selectByMouse: true

                            color: root.foregroundColor
                            placeholderTextColor: root.mutedColor
                            selectionColor: root.accentColor
                            selectedTextColor: root.backgroundColor

                            cursorDelegate: Rectangle {
                                width: 2
                                color: root.accentColor
                            }

                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize

                            background: Rectangle {
                                radius: 8
                                color: root.backgroundColor
                                border.width: passwordInput.activeFocus ? 1 : 0
                                border.color: root.accentColor
                            }

                            onTextChanged: root.password = text

                            onPressed: {
                                forceActiveFocus()
                            }

                            onAccepted: {
                                if (root.password.length > 0)
                                    root.connectToNetwork(
                                        root.selectedSsid,
                                        root.password
                                    )
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true

                            Item {
                                Layout.fillWidth: true
                            }

                            Button {
                                text: "Cancel"

                                onClicked: {
                                    passwordPage.visible = false
                                    root.password = ""
                                    passwordInput.text = ""
                                }
                            }

                            Button {
                                text: root.connecting
                                    ? "Connecting..."
                                    : "Connect"

                                enabled: !root.connecting
                                    && root.password.length > 0

                                onClicked: {
                                    root.connectToNetwork(
                                        root.selectedSsid,
                                        root.password
                                    )
                                }
                            }
                        }
                    }
                }

                // FOOTER

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32

                    radius: 9
                    color: root.surfaceColor

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        Rectangle {
                            Layout.preferredWidth: 7
                            Layout.preferredHeight: 7

                            radius: 4

                            color: root.connecting
                                ? "#e5b567"
                                : root.wifiEnabled
                                    ? "#8db8a0"
                                    : root.mutedColor
                        }

                        Text {
                            Layout.fillWidth: true

                            text: root.statusMessage

                            color: root.mutedColor
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize - 2

                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    // =====================================================
    // INITIALIZATION
    // =====================================================

    Component.onCompleted: {
        applyConfig()
        refreshStatus()
        refreshConnection()
    }
}
