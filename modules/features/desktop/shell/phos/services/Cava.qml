pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int bandCount: 64
    readonly property int range: 1000
    readonly property bool active: readers > 0 && !Shell.powerSaving

    property int readers: 0
    property var levels: Array(bandCount).fill(0)
    property bool silent: true

    function ingest(frame: var): void {
        silent = !frame.some(level => level > 0);
        levels = frame;
    }

    Process {
        running: root.active
        command: ["cava", "-p", Quickshell.shellPath("services/cava.conf")]
        stdout: SplitParser {
            onRead: line => root.ingest(line.split(";", root.bandCount).map(value => Math.min(1, (Number(value) || 0) / root.range)))
        }
        onRunningChanged: {
            if (!running)
                root.ingest(Array(root.bandCount).fill(0));
        }
    }
}
