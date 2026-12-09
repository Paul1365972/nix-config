pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "DisplayMath.js" as DisplayMath
import "DisplayLayouts.js" as DisplayLayouts

Singleton {
    id: root

    readonly property int confirmSeconds: 15

    property var monitors: []
    property bool loaded: false
    property var records: read()
    property var layout: null
    property var undo: null
    property var pending: null
    property int secondsLeft: 0
    property bool restored: false
    property var configured: []
    property string failure: ""

    readonly property string setKey: DisplayMath.setKey(monitors)
    readonly property var modes: DisplayLayouts.available(monitors)
    readonly property string mode: layout ? DisplayLayouts.modeOf(layout, monitors) : "extend"
    readonly property var outputs: layout ? DisplayLayouts.outputs(layout, monitors) : []
    readonly property bool hasSaved: records[setKey] !== undefined
    readonly property bool confirming: pending !== null

    signal reverted

    Component.onCompleted: refresh()

    function read(): var {
        try {
            const parsed = JSON.parse(file.text());
            return parsed !== null && typeof parsed === "object" ? parsed : {};
        } catch (error) {
            return {};
        }
    }

    function remember(next: var): void {
        if (setKey === "")
            return;
        const updated = Object.assign({}, records);
        if (next === null)
            delete updated[setKey];
        else
            updated[setKey] = DisplayLayouts.recordOf(monitors, next);
        records = updated;
        file.setText(JSON.stringify(updated, null, 4));
    }

    function refresh(): void {
        query.request();
    }

    function receive(json: string): void {
        const previousSet = setKey;
        monitors = DisplayMath.parse(json);
        loaded = true;
        const present = monitors.map(monitor => monitor.name);
        const departed = configured.filter(name => !present.includes(name));
        if (restored && setKey === previousSet) {
            if (departed.length > 0)
                send([], departed);
            return;
        }
        restored = true;
        pending = null;
        layout = DisplayLayouts.layoutFrom(monitors, records[setKey]) ?? DisplayLayouts.comfortable(monitors);
        const live = monitors.map(monitor => monitor.live);
        if (departed.length > 0 || !DisplayLayouts.sameOutputs(outputs, live))
            send(outputs, departed);
    }

    function send(sent: var, departed: var): void {
        failure = "";
        const named = sent.map(output => output.name);
        configured = configured.filter(name => !departed.includes(name) && !named.includes(name)).concat(named);
        job.createObject(root, {
            command: ["hyprctl", "eval", DisplayLayouts.lua(sent, departed)],
            done: (exitCode, output, complaint) => {
                if (exitCode !== 0 || output !== "ok")
                    root.failure = complaint || output || "Hyprland refused the change";
            }
        });
    }

    function apply(next: var): void {
        const nextOutputs = DisplayLayouts.outputs(next, monitors);
        if (DisplayLayouts.sameOutputs(nextOutputs, outputs))
            return;
        if (!confirming)
            undo = layout;
        pending = next;
        layout = next;
        secondsLeft = confirmSeconds;
        send(nextOutputs, []);
    }

    function commit(next: var): void {
        pending = null;
        layout = next;
        remember(next);
        send(outputs, []);
    }

    function choose(key: string): void {
        if (layout === null || !modes.some(candidate => candidate.key === key))
            return;
        const next = DisplayLayouts.withMode(layout, key);
        const settled = DisplayLayouts.outputs(confirming ? undo : layout, monitors);
        if (DisplayLayouts.darkensWatchedScreen(settled, DisplayLayouts.outputs(next, monitors), monitors))
            apply(next);
        else
            commit(next);
    }

    function keep(): void {
        if (!confirming)
            return;
        pending = null;
        remember(layout);
    }

    function revert(): void {
        if (!confirming)
            return;
        pending = null;
        layout = undo;
        send(outputs, []);
        reverted();
    }

    function reset(): void {
        pending = null;
        remember(null);
        job.createObject(root, { command: ["hyprctl", "reload"] });
    }

    FileView {
        id: file
        path: Settings.isGreeter ? "" : `${Quickshell.env("HOME")}/.local/state/phos/displays.json`
        blockLoading: true
        printErrors: false
    }

    CoalescingProcess {
        id: query
        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: root.receive(text)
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
            if (event.name === "configreloaded") {
                root.restored = false;
                root.configured = [];
                root.refresh();
            } else if (event.name === "monitoradded" || event.name === "monitorremoved") {
                root.refresh();
            }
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
        function choose(mode: string): string {
            const offered = root.modes.map(candidate => candidate.key);
            if (!offered.includes(mode))
                return offered.length === 0 ? "only one display is connected" : `unknown mode, this set of displays offers: ${offered.join(", ")}`;
            root.choose(mode);
            return "";
        }
        function state(): string {
            return JSON.stringify({ set: root.setKey, saved: root.hasSaved, mode: root.mode, confirming: root.confirming, failure: root.failure, outputs: root.outputs }, null, 2);
        }
    }
}
