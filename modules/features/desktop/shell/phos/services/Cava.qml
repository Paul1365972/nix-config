pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int barCount: 32
    readonly property real attack: 0.7
    readonly property real decay: 0.3

    property int refCount: 0
    property var levels: Array(barCount).fill(0)

    readonly property bool active: refCount > 0 && !Shell.powerSaving
    readonly property var bars: levels.map(level => Math.round(level))

    function acquire(): void {
        refCount += 1;
    }

    function release(): void {
        refCount = Math.max(0, refCount - 1);
    }

    function ingest(line: string): void {
        const frame = line.split(";");
        levels = levels.map((level, index) => {
            const target = Math.max(0, Math.min(100, Number(frame[index]) || 0));
            return level + (target - level) * (target > level ? attack : decay);
        });
    }

    Process {
        running: root.active
        command: ["cava", "-p", Quickshell.shellPath("panels/cava.conf")]
        stdout: SplitParser {
            onRead: line => root.ingest(line)
        }
        onRunningChanged: {
            if (!running)
                root.levels = Array(root.barCount).fill(0);
        }
    }
}
