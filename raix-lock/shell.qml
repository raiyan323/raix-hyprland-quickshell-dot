import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

ShellRoot {
    id: root

    property string pendingPassword: ""
    property string statusMessage: ""
    property bool authError: false
    property int failures: 0
    property int cooldown: 0

    Component.onCompleted: Quickshell.watchFiles = false

    function fail(message) {
        pendingPassword = ""
        authError = true
        statusMessage = message
        failures += 1
        if (failures % 5 === 0)
            cooldown = 30
    }

    function authenticate(password) {
        if (pam.active || cooldown > 0 || password.length === 0)
            return

        pendingPassword = password
        authError = false
        statusMessage = "Checking..."

        if (!pam.start())
            fail("Could not start authentication")
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.cooldown > 0
        onTriggered: root.cooldown -= 1
    }

    WlSessionLock {
        id: sessionLock
        locked: true

        WlSessionLockSurface {
            color: "#0f1020"

            LockScreen {
                anchors.fill: parent
                statusMessage: root.cooldown > 0
                    ? "Too many attempts. Wait " + root.cooldown + "s"
                    : root.statusMessage
                authError: root.authError
                authenticating: pam.active
                blocked: root.cooldown > 0
                failures: root.failures
                onAuthenticate: password => root.authenticate(password)
            }
        }
    }

    PamContext {
        id: pam
        config: "raix-lock"

        onPamMessage: {
            if (responseRequired) {
                respond(root.pendingPassword)
                root.pendingPassword = ""
            }
        }

        onCompleted: result => {
            root.pendingPassword = ""

            if (result === PamResult.Success) {
                sessionLock.locked = false
                Qt.quit()
            } else {
                root.fail("Incorrect password")
            }
        }

        onError: error => {
            root.pendingPassword = ""
            root.authError = true
            root.statusMessage = "Authentication error"
        }
    }
}