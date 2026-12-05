pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    property real value: 0
    property bool available: false
    property var monitorBuses: ({})

    signal changedByUser(level: real)

    function set(fraction: real): void {
        const percent = Math.round(Math.max(0, Math.min(1, fraction)) * 100);
        value = percent / 100;
        ctl.run(["set", `${percent}%`]);
        changedByUser(value);
    }

    function step(tenths: int): void {
        const bus = monitorBuses[Hyprland.focusedMonitor?.name ?? ""];
        if (bus === undefined)
            set((Math.round(value * 10) + tenths) / 10);
        else
            monitor.step(bus, tenths);
    }

    Component.onCompleted: {
        ctl.run(["info"]);
        monitorDetection.running = true;
    }

    Connections {
        target: Quickshell
        function onScreensChanged(): void {
            monitorDetection.running = true;
        }
    }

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

    Process {
        id: monitorDetection

        command: ["ddcutil", "detect", "--terse"]

        stdout: StdioCollector {
            onStreamFinished: {
                const buses = {};
                for (const block of text.split(/\n\s*\n/)) {
                    const bus = block.match(/\/dev\/i2c-(\d+)/);
                    const connector = block.match(/DRM connector:\s+card\d+-(\S+)/);
                    if (block.trim().startsWith("Display") && bus && connector)
                        buses[connector[1]] = bus[1];
                }
                root.monitorBuses = buses;
            }
        }
    }

    Process {
        id: monitor

        property var queued: null

        function step(bus: string, tenths: int): void {
            if (running) {
                queued = [bus, tenths];
                return;
            }
            command = ["sh", "-c", `
                set -- "$1" "$2" $(ddcutil --bus "$1" --brief getvcp 10 | grep '^VCP')
                level=$(( ($6 * 10 + $7 / 2) / $7 + $2 ))
                [ "$level" -lt 0 ] && level=0
                [ "$level" -gt 10 ] && level=10
                ddcutil --bus "$1" setvcp 10 $(( level * $7 / 10 )) && echo "$level"
            `, "monitor-brightness", bus, String(tenths)];
            running = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const level = parseInt(text.trim());
                if (!isNaN(level))
                    root.changedByUser(level / 10);
            }
        }

        onExited: {
            if (queued) {
                const [bus, tenths] = queued;
                queued = null;
                step(bus, tenths);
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
