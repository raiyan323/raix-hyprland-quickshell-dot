import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

ShellRoot {
    id: root

    property string pendingPassword: ""
    property string statusMessage: "Enter your password"
    property bool authError: false

    WlSessionLock {
        id: sessionLock

        // This configuration is started by Super + L.
        locked: true

        surface: Component {
            WlSessionLockSurface {
                LockScreen {
                    anchors.fill: parent

                    statusMessage: root.statusMessage
                    authError: root.authError
                    authenticating: pam.active

                    onAuthenticate: password => {
                        if (pam.active || password.length === 0)
                            return

                        root.pendingPassword = password
                        root.statusMessage = "Authenticating..."
                        root.authError = false

                        if (!pam.start()) {
                            root.pendingPassword = ""
                            root.statusMessage = "Could not start authentication"
                            root.authError = true
                        }
                    }
                }
            }
        }
    }

    PamContext {
        id: pam

        config: "raix-lock"

        onPamMessage: {
            if (pam.responseRequired) {
                pam.respond(root.pendingPassword)
                root.pendingPassword = ""
            } else if (pam.message.length > 0) {
                root.statusMessage = pam.message
            }
        }

        onCompleted: result => {
            root.pendingPassword = ""

            if (result === PamResult.Success) {
                root.statusMessage = "Unlocked"
                root.authError = false

                // Unlock only after successful PAM authentication.
                sessionLock.locked = false
            } else {
                root.statusMessage = "Incorrect password. Try again."
                root.authError = true
            }
        }

        onError: error => {
            root.pendingPassword = ""
            root.statusMessage = "Authentication error"
            root.authError = true
        }
    }
}
