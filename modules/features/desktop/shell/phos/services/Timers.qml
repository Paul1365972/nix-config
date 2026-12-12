pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "Duration.js" as Duration

Singleton {
    id: root

    readonly property var durationPattern: /^(?:(\d+)\s*h)?\s*(?:(\d+)\s*m(?:in)?)?\s*(?:(\d+)\s*s)?(?:\s+(\S.*))?$/i

    property var entries: read()

    readonly property var timers: entries.map(entry => describe(entry, clock.date.getTime()))
    readonly property int count: entries.length
    readonly property bool ticking: entries.some(entry => entry.endsAt > 0)
    readonly property var soonest: timers.filter(timer => !timer.paused).sort((left, right) => left.remainingSeconds - right.remainingSeconds)[0] ?? null

    Component.onCompleted: finishDue()

    function read(): var {
        try {
            const parsed = JSON.parse(file.text());
            return Array.isArray(parsed) ? parsed : [];
        } catch (error) {
            return [];
        }
    }

    function store(next: var): void {
        entries = next;
        file.setText(JSON.stringify(next, null, 4));
    }

    function describe(entry: var, now: real): var {
        const paused = entry.endsAt === 0;
        const remaining = paused ? entry.remaining : Math.max(0, Math.min(entry.total, Math.ceil((entry.endsAt - now) / 1000)));
        return {
            id: entry.id,
            name: entry.name,
            label: entry.name || `${spoken(entry.total)} timer`,
            endsAt: entry.endsAt,
            totalSeconds: entry.total,
            remainingSeconds: remaining,
            remainingText: Duration.clock(remaining),
            progress: entry.total > 0 ? 1 - remaining / entry.total : 1,
            paused: paused
        };
    }

    function parse(text: string): var {
        const parts = durationPattern.exec(text.trim());
        if (!parts || (parts[1] === undefined && parts[2] === undefined && parts[3] === undefined))
            return null;
        const seconds = Number(parts[1] ?? 0) * 3600 + Number(parts[2] ?? 0) * 60 + Number(parts[3] ?? 0);
        return seconds > 0 ? { seconds: seconds, name: (parts[4] ?? "").trim() } : null;
    }

    function spoken(seconds: int): string {
        const parts = [[Math.floor(seconds / 3600), "h"], [Math.floor(seconds / 60) % 60, "min"], [seconds % 60, "s"]];
        return parts.filter(part => part[0] > 0).map(part => `${part[0]} ${part[1]}`).join(" ");
    }

    function start(seconds: int, name: string): string {
        if (seconds <= 0)
            return "";
        const id = `t-${Date.now()}`;
        store(entries.concat([{ id: id, name: name.trim(), total: seconds, endsAt: Date.now() + seconds * 1000, remaining: seconds }]));
        return id;
    }

    function startFrom(text: string): string {
        const parsed = parse(text);
        return parsed ? start(parsed.seconds, parsed.name) : "";
    }

    function change(id: string, patch: var): void {
        store(entries.map(entry => entry.id === id ? Object.assign({}, entry, patch(entry)) : entry));
    }

    function pause(id: string): void {
        change(id, entry => entry.endsAt === 0 ? {} : { endsAt: 0, remaining: Math.max(1, Math.ceil((entry.endsAt - Date.now()) / 1000)) });
    }

    function resume(id: string): void {
        change(id, entry => entry.endsAt === 0 ? { endsAt: Date.now() + entry.remaining * 1000 } : {});
    }

    function toggle(id: string): void {
        if (entries.find(entry => entry.id === id)?.endsAt === 0)
            resume(id);
        else
            pause(id);
    }

    function cancel(id: string): void {
        store(entries.filter(entry => entry.id !== id));
    }

    function finishDue(): void {
        const now = Date.now();
        const due = entries.filter(entry => entry.endsAt > 0 && entry.endsAt <= now);
        if (due.length === 0)
            return;
        store(entries.filter(entry => !due.includes(entry)));
        Quickshell.execDetached(["pw-play", Quickshell.shellPath("data/timer-finished.oga")]);
        for (const entry of due)
            Quickshell.execDetached(["notify-send", "--app-name", "Timer", "--icon", "alarm-symbolic", "--urgency", "critical", entry.name || "Timer finished", `${spoken(entry.total)} are up`]);
    }

    SystemClock {
        id: clock
        enabled: root.ticking
        precision: SystemClock.Seconds
        onDateChanged: root.finishDue()
    }

    Variants {
        model: root.entries.map(entry => entry.id)

        ActivitySource {
            required property string modelData
            readonly property var entry: root.entries.find(candidate => candidate.id === modelData) ?? null
            readonly property bool paused: entry?.endsAt === 0

            active: entry !== null
            activity: ({
                id: `timer:${modelData}`, icon: paused ? "pause" : "timer", label: entry?.name || "Timer",
                urgency: 2, paused: paused, duration: entry?.total,
                endsAt: paused ? undefined : entry?.endsAt,
                remaining: paused ? entry?.remaining : undefined,
                primary: { icon: paused ? "play_arrow" : "pause", label: paused ? "Resume" : "Pause", run: () => root.toggle(modelData) },
                secondary: { icon: "close", label: "Cancel", run: () => root.cancel(modelData) }
            })
        }
    }

    FileView {
        id: file
        path: Settings.isGreeter ? "" : `${Quickshell.env("HOME")}/.local/state/phos/timers.json`
        blockLoading: true
        printErrors: false
    }
}
