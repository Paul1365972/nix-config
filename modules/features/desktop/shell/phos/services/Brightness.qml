pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property real value: 0
    property bool available: false
    property bool announce: false

    signal changedByUser

    function set(fraction: real): void {
        const percent = Math.round(Math.max(0.01, Math.min(1, fraction)) * 100);
        value = percent / 100;
        ctl.run(["set", `${percent}%`]);
        changedByUser();
    }

    Component.onCompleted: ctl.run(["info"])

    Process {
        id: ctl

        property var queued: null

        function run(args: var): void {
            if (running) {
                queued = args;
                return;
            }
            command = ["brightnessctl", "--class=backlight", "--machine-readable", ...args];
            running = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split(",");
                const max = Number(fields[4]);
                root.available = max > 0;
                if (root.available)
                    root.value = Number(fields[2]) / max;
                if (root.announce) {
                    root.announce = false;
                    root.changedByUser();
                }
            }
        }

        onExited: {
            if (queued) {
                const next = queued;
                queued = null;
                run(next);
            }
        }
    }

    IpcHandler {
        target: "brightness"
        function refresh(): void {
            root.announce = true;
            ctl.run(["info"]);
        }
    }
}
