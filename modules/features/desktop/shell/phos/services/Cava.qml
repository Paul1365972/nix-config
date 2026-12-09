pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int bandCount: 64
    readonly property int range: 1000
    readonly property real audibleLevel: 0.012
    readonly property bool active: readers > 0

    property int readers: 0
    property bool alive: true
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
        stalled.restart();
    }

    function rest(): void {
        ingest(Array(bandCount).fill(0));
        stalled.stop();
    }

    Timer {
        id: quiet
        interval: 1400
        onTriggered: root.silent = true
    }

    Timer {
        id: stalled
        interval: 180
        onTriggered: root.rest()
    }

    Timer {
        id: revive
        interval: 3000
        onTriggered: root.alive = true
    }

    Process {
        running: root.active && root.alive
        command: ["cava", "-p", Quickshell.shellPath("services/cava.conf")]
        stdout: SplitParser {
            onRead: line => root.ingest(line.split(";", root.bandCount).map(value => Math.min(1, (Number(value) || 0) / root.range)))
        }
        onRunningChanged: {
            if (running)
                return;
            root.rest();
            quiet.stop();
            root.silent = true;
            if (root.active) {
                root.alive = false;
                revive.restart();
            }
        }
    }
}
