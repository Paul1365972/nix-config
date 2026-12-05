pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property real value: 0
    property bool available: false

    signal changedByUser

    function set(fraction: real): void {
        const percent = Math.round(Math.max(0.01, Math.min(1, fraction)) * 100);
        value = percent / 100;
        ctl.run(["set", `${percent}%`]);
        changedByUser();
    }

    function step(tenths: int): void {
        set((Math.round(value * 10) + tenths) / 10);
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
        function up(): void {
            root.step(1);
        }
        function down(): void {
            root.step(-1);
        }
    }
}
