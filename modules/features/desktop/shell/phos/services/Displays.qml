pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "DisplayMath.js" as DisplayMath

Singleton {
    id: root

    readonly property int confirmSeconds: 15
    readonly property string connected: Hyprland.monitors.values.map(monitor => monitor.name).sort().join(",")

    property var monitors: []
    property bool loaded: false
    property var arrangements: read()
    property var undo: null
    property var pending: null
    property int secondsLeft: 0
    property bool keeping: false
    property bool restored: false
    property bool stale: false
    property string failure: ""

    readonly property string setKey: DisplayMath.setKey(monitors)
    readonly property var liveSpecs: monitors.map(monitor => monitor.spec)
    readonly property var savedSpecs: arrangements[setKey] ? DisplayMath.specsFor(monitors, arrangements[setKey]) : null
    readonly property bool hasSaved: savedSpecs !== null
    readonly property bool confirming: pending !== null && !keeping

    signal reverted

    onConnectedChanged: refresh()
    Component.onCompleted: refresh()

    function read(): var {
        try {
            const parsed = JSON.parse(file.text());
            return parsed !== null && typeof parsed === "object" ? parsed : {};
        } catch (error) {
            return {};
        }
    }

    function remember(specs: var): void {
        if (setKey === "")
            return;
        const next = Object.assign({}, arrangements);
        if (specs === null)
            delete next[setKey];
        else
            next[setKey] = DisplayMath.savedFrom(monitors, specs);
        arrangements = next;
        file.setText(JSON.stringify(next, null, 4));
    }

    function refresh(): void {
        stale = query.running;
        query.running = true;
    }

    function receive(json: string): void {
        const previousSet = setKey;
        monitors = DisplayMath.parse(json);
        loaded = true;
        if (keeping) {
            keeping = false;
            pending = null;
            restored = true;
            remember(liveSpecs);
        } else if (setKey !== previousSet) {
            restored = false;
        }
        if (confirming || restored || savedSpecs === null)
            return;
        restored = true;
        if (!DisplayMath.sameSpecs(savedSpecs, liveSpecs))
            send(savedSpecs);
    }

    function send(specs: var): void {
        failure = "";
        job.createObject(root, {
            command: ["hyprctl", "eval", DisplayMath.lua(specs)],
            done: (exitCode, output, complaint) => {
                if (exitCode !== 0 || /error/i.test(output))
                    root.failure = complaint || output || "Hyprland refused the change";
                root.refresh();
            }
        });
    }

    function apply(specs: var): void {
        if (DisplayMath.sameSpecs(specs, liveSpecs))
            return;
        undo = liveSpecs;
        pending = specs;
        secondsLeft = confirmSeconds;
        send(specs);
    }

    function keep(): void {
        if (!confirming)
            return;
        keeping = true;
        refresh();
    }

    function revert(): void {
        if (!confirming)
            return;
        pending = null;
        send(undo);
        reverted();
    }

    function reset(): void {
        pending = null;
        remember(null);
        job.createObject(root, { command: ["hyprctl", "reload"], done: () => root.refresh() });
    }

    FileView {
        id: file
        path: Settings.isGreeter ? "" : `${Quickshell.env("HOME")}/.local/state/phos/displays.json`
        blockLoading: true
        printErrors: false
    }

    Process {
        id: query
        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: root.receive(text)
        }
        onExited: {
            if (root.stale)
                Qt.callLater(root.refresh);
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.confirming
        onTriggered: {
            root.secondsLeft--;
            if (root.secondsLeft <= 0)
                root.revert();
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            if (event.name !== "configreloaded" || root.confirming)
                return;
            if (root.hasSaved)
                root.send(root.savedSpecs);
            else
                root.refresh();
        }
    }

    Component {
        id: job

        Command {}
    }

    IpcHandler {
        target: "displays"

        function keep(): void { root.keep(); }
        function revert(): void { root.revert(); }
        function reset(): void { root.reset(); }
        function state(): string {
            return JSON.stringify({ set: root.setKey, saved: root.hasSaved, confirming: root.confirming, failure: root.failure, monitors: root.liveSpecs }, null, 2);
        }
    }
}
