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
        const monitor = Hyprland.focusedMonitor?.name ?? "";
        const target = monitor.startsWith("eDP") ? "backlight" : monitorBuses[monitor];
        if (target)
            stepper.step(target, tenths);
    }

    function refresh(): void {
        ctl.run(["info"]);
        monitorDetection.request();
    }

    Component.onCompleted: refresh()

    Connections {
        target: Quickshell
        function onScreensChanged(): void { monitorDetection.request(); }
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

    CoalescingProcess {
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

        property string target
        property var queued: null

        function step(target: string, tenths: int): void {
            if (running) {
                queued = { target, tenths: (queued?.target === target ? queued.tenths : 0) + tenths };
                return;
            }
            stepper.target = target;
            command = ["brightness-step", target, String(tenths)];
            running = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const level = parseInt(text);
                if (isNaN(level))
                    return;
                if (stepper.target === "backlight")
                    root.value = level / 10;
                root.changedByUser(level / 10);
            }
        }

        onExited: {
            if (queued) {
                const next = queued;
                queued = null;
                step(next.target, next.tenths);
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
