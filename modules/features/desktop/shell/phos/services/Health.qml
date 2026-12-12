pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "HealthChecks.js" as HealthChecks

Singleton {
    id: root

    property int readers: 0
    property int watchers: 0
    property var units: ({})
    property var connections: null
    property var activities: []
    property var muted: ({})

    readonly property var severity: ["ok", "absent", "unknown", "starting", "down"]
    readonly property string runtimeDirectory: Quickshell.env("XDG_RUNTIME_DIR")
    readonly property var checks: HealthChecks.list
    readonly property var userUnits: [].concat(...checks.map(check => check.userUnits ?? []))
    readonly property var systemUnits: [].concat(...checks.map(check => check.systemUnits ?? []))
    readonly property var activityFiles: checks.filter(check => check.activity).map(check => `${runtimeDirectory}/${check.activity.runtimeFile}`)

    readonly property string servicesJson: JSON.stringify(checks.map(judge))
    readonly property var services: JSON.parse(servicesJson)
    readonly property var failing: services.filter(service => service.state === "down")
    readonly property var alerts: failing.filter(service => !service.quiet && !service.muted)

    onWatchersChanged: {
        if (watchers > 0)
            refresh();
    }
    onFailingChanged: {
        const kept = {};
        for (const service of failing) {
            if (muted[service.id])
                kept[service.id] = true;
        }
        if (Object.keys(kept).length !== Object.keys(muted).length)
            muted = kept;
    }

    function unitFinding(name: string): var {
        const unit = units[name];
        if (!unit)
            return { state: "unknown", detail: "Waiting for an answer" };
        if (unit.LoadState === "not-found")
            return { state: "absent", detail: "Not installed" };
        if (unit.ActiveState === "active")
            return { state: "ok", detail: "Running" };
        if (unit.ActiveState === "activating" || unit.ActiveState === "reloading")
            return { state: "starting", detail: "Starting…" };
        return { state: "down", detail: unit.ActiveState === "failed" ? "Failed" : "Stopped" };
    }

    function connectionFinding(pattern: string): var {
        if (connections === null)
            return { state: "unknown", detail: "Waiting for an answer" };
        const matcher = new RegExp(pattern, "i");
        const active = connections.find(line => matcher.test(line));
        if (!active)
            return { state: "down", detail: "Disconnected" };
        return { state: "ok", detail: active.replace(/\\:/g, "\u0000").split(":")[0].replace(/\u0000/g, ":") };
    }

    function judge(check: var): var {
        const findings = (check.userUnits ?? []).concat(check.systemUnits ?? []).map(unitFinding);
        if (check.connectionPattern)
            findings.push(connectionFinding(check.connectionPattern));
        const worst = findings.reduce((worse, finding) => severity.indexOf(finding.state) > severity.indexOf(worse.state) ? finding : worse, findings[0] ?? { state: "unknown", detail: "Nothing to check" });
        const busy = check.activity !== undefined && activities.includes(check.activity.runtimeFile);
        return Object.assign({}, check, {
            state: worst.state,
            detail: worst.state === "ok" && busy ? check.activity.label : worst.detail,
            startable: (check.userUnits ?? []).length > 0 && (worst.state === "ok" || worst.state === "down"),
            muted: muted[check.id] === true
        });
    }

    function absorbUnits(text: string): void {
        const known = Object.assign({}, units);
        for (const block of text.trim().split(/\n\s*\n/)) {
            const unit = {};
            for (const line of block.split("\n")) {
                const cut = line.indexOf("=");
                if (cut > 0)
                    unit[line.slice(0, cut)] = line.slice(cut + 1);
            }
            if (unit.Id)
                known[unit.Id] = unit;
        }
        units = known;
    }

    function refresh(): void {
        userProbe.running = userUnits.length > 0;
        systemProbe.running = systemUnits.length > 0;
        connectionProbe.running = checks.some(check => check.connectionPattern);
        activityProbe.running = activityFiles.length > 0;
    }

    function control(verb: string, id: string): void {
        const names = checks.find(check => check.id === id)?.userUnits ?? [];
        if (names.length > 0)
            job.createObject(root, { command: ["systemctl", "--user", verb, "--"].concat(names), done: () => refresh() });
    }

    function start(id: string): void {
        control("start", id);
    }

    function restart(id: string): void {
        control("restart", id);
    }

    function launch(id: string): void {
        const command = checks.find(check => check.id === id)?.launchCommand ?? [];
        if (command.length > 0)
            Quickshell.execDetached(command);
    }

    function setMuted(id: string, quiet: bool): void {
        const next = Object.assign({}, muted);
        if (quiet)
            next[id] = true;
        else
            delete next[id];
        muted = next;
    }

    Timer {
        interval: root.watchers > 0 ? 5000 : 30000
        running: root.readers + root.watchers > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    UnitProbe {
        id: userProbe
        command: ["systemctl", "--user", "show", "--property=Id,LoadState,ActiveState", "--"].concat(root.userUnits)
    }

    UnitProbe {
        id: systemProbe
        command: ["systemctl", "show", "--property=Id,LoadState,ActiveState", "--"].concat(root.systemUnits)
    }

    Process {
        id: connectionProbe
        command: ["nmcli", "--terse", "--fields", "NAME,DEVICE,TYPE", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: root.connections = text.trim().split("\n").filter(Boolean)
        }
    }

    Process {
        id: activityProbe
        command: ["ls", "-d", "--"].concat(root.activityFiles)
        stdout: StdioCollector {
            onStreamFinished: root.activities = text.trim().split("\n").filter(Boolean).map(path => path.slice(root.runtimeDirectory.length + 1))
        }
    }

    Component {
        id: job

        Command {}
    }

    component UnitProbe: Process {
        stdout: StdioCollector {
            onStreamFinished: root.absorbUnits(text)
        }
    }

    IpcHandler {
        target: "health"

        function start(id: string): void {
            root.start(id);
        }

        function restart(id: string): void {
            root.restart(id);
        }
    }
}
