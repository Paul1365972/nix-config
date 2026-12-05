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
        stepper.step(monitorBuses[Hyprland.focusedMonitor?.name ?? ""] ?? "backlight", tenths);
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
        id: stepper

        property var queued: null

        function step(target: string, tenths: int): void {
            if (running) {
                queued = [target, tenths];
                return;
            }
            command = ["sh", "-c", `
                if [ "$1" = backlight ]; then
                    set -- "$1" "$2" $(brightnessctl --class=backlight --machine-readable info | cut -d, -f3,5 | tr , ' ')
                else
                    set -- "$1" "$2" $(ddcutil --bus "$1" --brief getvcp 10 | grep '^VCP' | cut -d' ' -f4,5)
                fi
                level=$(( ($3 * 10 + $4 / 2) / $4 + $2 ))
                [ "$level" -lt 0 ] && level=0
                [ "$level" -gt 10 ] && level=10
                if [ "$1" = backlight ]; then
                    brightnessctl --class=backlight --quiet set $(( level * $4 / 10 ))
                else
                    ddcutil --bus "$1" setvcp 10 $(( level * $4 / 10 ))
                fi && echo "$level"
            `, "brightness-step", target, String(tenths)];
            running = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const level = parseInt(text.trim());
                if (isNaN(level))
                    return;
                if (stepper.command[4] === "backlight")
                    root.value = level / 10;
                root.changedByUser(level / 10);
            }
        }

        onExited: {
            if (queued) {
                const [target, tenths] = queued;
                queued = null;
                step(target, tenths);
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
