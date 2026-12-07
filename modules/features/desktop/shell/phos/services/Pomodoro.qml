pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias cycle: store.cycle
    property alias session: store.session
    property bool moving: false

    readonly property var phases: ({
        focus: { label: "Focus", icon: "target" },
        shortBreak: { label: "Break", icon: "coffee" },
        longBreak: { label: "Long break", icon: "weekend" }
    })
    readonly property bool active: session !== null

    function icon(timerId: string): string {
        return session?.timer === timerId ? phases[session.phase].icon : "timer";
    }

    function entry(timerId: string): var {
        return Timers.entries.find(candidate => candidate.id === timerId) ?? null;
    }

    function begin(phase: string, round: int): void {
        moving = true;
        const timer = Timers.start(Math.max(1, Math.round(cycle[phase] * 60)), phase === "focus" ? `Focus ${round}/${cycle.rounds}` : phases[phase].label);
        moving = false;
        session = { timer: timer, phase: phase, round: round, endsAt: entry(timer).endsAt };
    }

    function beginAfter(finished: var): void {
        if (finished.phase !== "focus")
            begin("focus", finished.phase === "longBreak" ? 1 : finished.round + 1);
        else
            begin(finished.round >= cycle.rounds ? "longBreak" : "shortBreak", finished.round);
    }

    function drop(): void {
        moving = true;
        Timers.cancel(session.timer);
        moving = false;
    }

    function follow(): void {
        if (!session || moving)
            return;
        const current = entry(session.timer);
        if (current === null && session.endsAt > 0 && Date.now() >= session.endsAt)
            beginAfter(session);
        else if (current === null)
            session = null;
        else if (current.endsAt !== session.endsAt)
            session = Object.assign({}, session, { endsAt: current.endsAt });
    }

    function toggle(): void {
        if (!active) {
            begin("focus", 1);
            return;
        }
        drop();
        session = null;
    }

    function skip(): void {
        if (!active)
            return;
        drop();
        beginAfter(session);
    }

    Connections {
        target: Timers
        function onEntriesChanged(): void { root.follow(); }
    }

    StateFile {
        name: "pomodoro"
        onLoaded: root.follow()

        JsonAdapter {
            id: store
            property var cycle: ({ focus: 25, shortBreak: 5, longBreak: 15, rounds: 4 })
            property var session: null
        }
    }

    IpcHandler {
        target: "pomodoro"

        function toggle(): void { root.toggle(); }
        function skip(): void { root.skip(); }
        function lengths(focus: real, shortBreak: real, longBreak: real, rounds: int): string {
            if (!(focus > 0 && shortBreak > 0 && longBreak > 0 && rounds > 0))
                return "give focus, break and long break in minutes, then the rounds before a long break";
            root.cycle = { focus: focus, shortBreak: shortBreak, longBreak: longBreak, rounds: rounds };
            return "";
        }
        function state(): string { return JSON.stringify(root.session); }
    }
}
