pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property real value: 0
    readonly property bool available: maximum > 0
    property int maximum: 0
    property bool announce: false
    property int pending: -1

    signal changedByUser

    function set(fraction: real): void {
        const percent = Math.round(Math.max(0.01, Math.min(1, fraction)) * 100);
        value = percent / 100;
        if (setter.running) {
            pending = percent;
        } else {
            setter.command = ["brightnessctl", "--class=backlight", "--quiet", "set", `${percent}%`];
            setter.running = true;
        }
        changedByUser();
    }

    function step(delta: real): void {
        set(value + delta);
    }

    Process {
        id: reader

        command: ["brightnessctl", "--class=backlight", "--machine-readable", "info"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split(",");
                if (fields.length >= 5) {
                    root.maximum = parseInt(fields[4]);
                    root.value = parseInt(fields[2]) / Math.max(1, root.maximum);
                }
                if (root.announce)
                    root.changedByUser();
                root.announce = false;
            }
        }
    }

    Process {
        id: setter

        onExited: {
            if (root.pending < 0)
                return;
            command = ["brightnessctl", "--class=backlight", "--quiet", "set", `${root.pending}%`];
            root.pending = -1;
            running = true;
        }
    }

    IpcHandler {
        target: "brightness"

        function refresh(): void {
            root.announce = true;
            reader.running = true;
        }
    }
}
