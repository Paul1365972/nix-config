pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.services

Scope {
    id: root

    property string password: ""
    property bool failed: false

    function engage(): void {
        state.locked = true;
        marker.setText("locked\n");
    }

    function release(): void {
        state.locked = false;
        Quickshell.execDetached(["rm", "-f", marker.path]);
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

    // A marker on disk re-engages the lock when the shell process restarts while locked.
    FileView {
        id: marker

        path: `${Quickshell.env("HOME")}/.local/state/phos/locked`
        printErrors: false
        onLoaded: state.locked = true
    }

    WlSessionLock {
        id: lock

        locked: state.locked
        onLockedChanged: {
            if (locked) {
                Panels.closeAll();
                root.password = "";
                root.failed = false;
            }
        }

        LockSurface {
            password: root.password
            failed: root.failed
            busy: pam.active
            onPasswordEdited: text => root.password = text
            onSubmitted: root.unlock()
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
            if (result === PamResult.Success) {
                root.release();
            } else {
                root.failed = true;
                root.password = "";
            }
        }
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            root.engage();
        }
    }
}
