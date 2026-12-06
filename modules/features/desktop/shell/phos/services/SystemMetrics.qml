pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool active: false
    property int cpuPercent: 0
    property int memoryPercent: 0
    property int temperatureCelsius: 0
    property real powerWatts: 0
    property string uptimeLabel: "0m"

    property double previousIdle: 0
    property double previousTotal: 0

    readonly property bool shouldPoll: active || Settings.rice === "sekaipop" || Settings.rice === "tsuki"

    Timer {
        interval: 2500
        repeat: true
        running: root.shouldPoll && !Shell.powerSaving
        triggeredOnStart: true
        onTriggered: {
            if (!reader.running)
                reader.running = true;
        }
    }

    Process {
        id: reader
        command: [
            "sh", "-c",
            "read -r _ u n s i io irq sirq st _ < /proc/stat; " +
            "echo \"cpu $((i+io)) $((u+n+s+i+io+irq+sirq+st))\"; " +
            "awk '/MemTotal:/{t=$2}/MemAvailable:/{a=$2}END{if(t>0)printf \"mem %d\\n\", int((t-a)*100/t)}' /proc/meminfo; " +
            "t=0; for z in /sys/class/thermal/thermal_zone*/temp; do [ -r \"$z\" ] && read -r v < \"$z\" && [ \"$v\" -gt \"$t\" ] && t=$v; done; echo \"temp $((t/1000))\"; " +
            "w=0; for p in /sys/class/power_supply/BAT*/power_now; do [ -r \"$p\" ] && read -r w < \"$p\" && break; done; echo \"pwr $w\"; " +
            "read -r up _ < /proc/uptime; echo \"up ${up%.*}\""
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of text.trim().split("\n")) {
                    const parts = line.trim().split(/\s+/);
                    if (parts[0] === "cpu") {
                        const idle = Number(parts[1] ?? 0);
                        const total = Number(parts[2] ?? 0);
                        if (root.previousTotal > 0 && total > root.previousTotal) {
                            const deltaIdle = idle - root.previousIdle;
                            const deltaTotal = total - root.previousTotal;
                            root.cpuPercent = Math.max(0, Math.min(100, Math.round((1 - deltaIdle / deltaTotal) * 100)));
                        }
                        root.previousIdle = idle;
                        root.previousTotal = total;
                    } else if (parts[0] === "mem") {
                        root.memoryPercent = Math.max(0, Math.min(100, Number(parts[1] ?? 0)));
                    } else if (parts[0] === "temp") {
                        root.temperatureCelsius = Number(parts[1] ?? 0);
                    } else if (parts[0] === "pwr") {
                        root.powerWatts = Math.round(Number(parts[1] ?? 0) / 100000) / 10;
                    } else if (parts[0] === "up") {
                        const seconds = Number(parts[1] ?? 0);
                        const hours = Math.floor(seconds / 3600);
                        const mins = Math.floor((seconds % 3600) / 60);
                        root.uptimeLabel = hours > 0 ? `${hours}h ${mins}m` : `${mins}m`;
                    }
                }
            }
        }
    }
}
