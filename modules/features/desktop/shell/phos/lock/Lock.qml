pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.theme
import qs.services

Scope {
    id: root

    property string password: ""
    property bool failed: false

    function engage(): void {
        state.locked = true;
        marker.setText("locked");
    }

    function release(): void {
        state.locked = false;
        marker.setText("");
    }

    function unlock(): void {
        if (pam.active)
            return;
        failed = false;
        pam.start();
    }

    PersistentProperties {
        id: state
        reloadableId: "lock"
        property bool locked: false
    }

    // The marker re-engages the lock when the shell process restarts while locked.
    FileView {
        id: marker
        path: `${Quickshell.env("XDG_RUNTIME_DIR")}/phos-locked`
        printErrors: false
        onLoaded: {
            if (text() !== "")
                state.locked = true;
        }
    }

    WlSessionLock {
        locked: state.locked
        onLockedChanged: {
            if (!locked)
                return;
            Shell.active = "";
            root.password = "";
            root.failed = false;
        }

        WlSessionLockSurface {
            color: Theme.background

            LockScreen {
                anchors.fill: parent
                password: root.password
                busy: pam.active
                failed: root.failed
                onPasswordEdited: text => root.password = text
                onSubmitted: root.unlock()
            }
        }
    }

    PamContext {
        id: pam
        config: "quickshell"
        onResponseRequiredChanged: {
            if (responseRequired)
                respond(root.password);
        }
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success)
                root.release();
            else
                root.failed = true;
        }
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.engage(); }
    }
}
