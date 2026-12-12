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
    property var accepted: null
    property var submission: null
    property var pending: null
    property int secondsLeft: 0
    property bool restored: false
    property var configured: []
    property string failure: ""

    readonly property var layout: pending ?? accepted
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

    function resume(): void {
        if (confirming)
            revert();
        restored = false;
        refresh();
    }

    function receive(json: string): void {
        const previousSet = setKey;
        const connected = DisplayMath.parse(json);
        if (!connected.length)
            return;
        monitors = connected;
        loaded = true;
        const present = monitors.map(monitor => monitor.name);
        const departed = configured.filter(name => !present.includes(name));
        if (restored && setKey === previousSet && departed.length === 0)
            return;
        restored = true;
        pending = null;
        accepted = DisplayLayouts.layoutFrom(monitors, records[setKey]) ?? DisplayLayouts.comfortable(monitors);
        const live = monitors.map(monitor => monitor.live);
        if (writer.running || departed.length > 0 || !DisplayLayouts.sameOutputs(outputs, live))
            send(accepted, null);
    }

    function send(next: var, onAccepted: var): void {
        const sent = DisplayLayouts.outputs(next, monitors);
        const names = sent.map(output => output.name);
        const departed = configured.filter(name => !names.includes(name));
        configured = Array.from(new Set(configured.concat(names)));
        submission = { names: names, onAccepted: onAccepted };
        writer.command = ["hyprctl", "eval", DisplayLayouts.lua(sent, departed)];
        writer.request();
    }

    function submit(next: var, confirm: bool): void {
        failure = "";
        send(next, () => {
            if (confirm) {
                secondsLeft = confirmSeconds;
                pending = next;
            } else {
                accepted = next;
                pending = null;
                remember(next);
            }
        });
    }

    function apply(next: var): void {
        if (!DisplayLayouts.sameOutputs(DisplayLayouts.outputs(next, monitors), outputs))
            submit(next, true);
    }

    function choose(key: string): void {
        if (!layout || !modes.some(candidate => candidate.key === key))
            return;
        const next = DisplayLayouts.withMode(layout, key);
        const before = DisplayLayouts.outputs(accepted, monitors);
        submit(next, DisplayLayouts.darkensWatchedScreen(before, DisplayLayouts.outputs(next, monitors), monitors));
    }

    function keep(): void {
        if (!confirming || submission)
            return;
        accepted = pending;
        pending = null;
        remember(accepted);
    }

    function revert(): void {
        if (!confirming)
            return;
        pending = null;
        send(accepted, null);
        reverted();
    }

    function reset(): void {
        const next = DisplayLayouts.comfortable(monitors);
        failure = "";
        send(next, () => {
            accepted = next;
            pending = null;
            remember(null);
        });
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
        stdout: StdioCollector { id: report }
        onSettled: exitCode => {
            if (exitCode === 0)
                root.receive(report.text);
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
                root.submission = null;
                root.pending = null;
                root.restored = false;
                root.configured = [];
                root.refresh();
            } else if (event.name === "monitoradded" || event.name === "monitorremoved") {
                root.refresh();
            }
        }
    }

    CoalescingProcess {
        id: writer

        stdout: StdioCollector { id: response }
        stderr: StdioCollector { id: errorOutput }
        onSettled: exitCode => {
            const sent = root.submission;
            root.submission = null;
            if (!sent)
                return;
            if (exitCode !== 0 || response.text.trim() !== "ok") {
                root.failure = errorOutput.text.trim() || response.text.trim() || "Hyprland refused the change";
                if (sent.onAccepted)
                    root.send(root.layout, null);
                return;
            }
            root.configured = sent.names;
            if (sent.onAccepted)
                sent.onAccepted();
        }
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
