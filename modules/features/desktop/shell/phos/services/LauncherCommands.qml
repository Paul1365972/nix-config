import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    readonly property int timersKept: Timers.count

    IpcHandler {
        target: "launcher"

        function open(query: string): void { LauncherQuery.open(query); }
    }

    IpcHandler {
        target: "timers"

        function start(text: string): string {
            return Timers.startFrom(text) || "not a duration, try 25m, 90s or 1h30m tea";
        }
        function pause(id: string): void { Timers.pause(id); }
        function resume(id: string): void { Timers.resume(id); }
        function cancel(id: string): void { Timers.cancel(id); }
        function list(): string { return JSON.stringify(Timers.timers); }
    }

    IpcHandler {
        target: "session"

        function lock(): void { Session.lock(); }
        function sleep(): void { Session.sleep(); }
        function logOut(): void { Session.logOut(); }
        function restart(): void { Session.restart(); }
        function shutDown(): void { Session.shutDown(); }
        function restartInto(target: string): string { return Session.restartInto(target); }
        function targets(): string { return Session.restartTargets.map(target => target.key).join(", "); }
    }
}
