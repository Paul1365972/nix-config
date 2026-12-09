pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property int bandCount: 64
    readonly property int range: 1000
    readonly property real audibleLevel: 0.012
    readonly property bool active: readers > 0

    property int readers: 0
    property var levels: Array(bandCount).fill(0)
    property int frame: 0
    property bool silent: true

    function ingest(next: var): void {
        levels = next;
        frame++;
        if (next.some(level => level > audibleLevel)) {
            silent = false;
            quiet.restart();
        }
    }

    Timer {
        id: quiet
        interval: 1400
        onTriggered: root.silent = true
    }

    Process {
        running: root.active && Pipewire.ready
        command: ["cava", "-p", Quickshell.shellPath("services/cava.conf")]
        stdout: SplitParser {
            onRead: line => root.ingest(line.split(";", root.bandCount).map(value => Math.min(1, (Number(value) || 0) / root.range)))
        }
        stderr: StdioCollector {
            id: complaint
        }
        onExited: exitCode => {
            root.ingest(Array(root.bandCount).fill(0));
            quiet.stop();
            root.silent = true;
            if (exitCode !== 0 && root.active)
                console.warn(`cava exited with ${exitCode}: ${complaint.text.trim()}`);
        }
    }
}
