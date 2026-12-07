pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import "Duration.js" as Duration

Singleton {
    id: root

    property int readers: 0
    property var entries: ({})
    property int registrations: 0

    readonly property var list: Object.values(entries).sort((left, right) => (right.urgency - left.urgency) || ((left.endsAt ?? Infinity) - (right.endsAt ?? Infinity)) || (left.order - right.order))
    readonly property int count: list.length
    readonly property var top: list[0] ?? null
    readonly property string idsJson: JSON.stringify(list.map(activity => activity.id))
    readonly property var ids: JSON.parse(idsJson)
    readonly property bool timed: list.some(activity => activity.startedAt !== undefined || activity.endsAt !== undefined)
    readonly property real now: clock.date.getTime()

    function register(activity: var): void {
        const order = entries[activity.id]?.order ?? ++registrations;
        entries = Object.assign({}, entries, { [activity.id]: Object.assign({ urgency: 0 }, activity, { order: order }) });
    }

    function update(id: string, patch: var): void {
        if (entries[id])
            register(Object.assign({}, entries[id], patch));
    }

    function remove(id: string): void {
        if (!entries[id])
            return;
        const kept = Object.assign({}, entries);
        delete kept[id];
        entries = kept;
    }

    function find(id: string): var {
        return entries[id] ?? null;
    }

    function run(id: string, action: string): bool {
        const chosen = entries[id]?.[action];
        if (!chosen)
            return false;
        chosen.run();
        return true;
    }

    function elapsed(activity: var): int {
        return activity?.startedAt === undefined ? -1 : Math.max(0, Math.floor((now - activity.startedAt) / 1000));
    }

    function remaining(activity: var): int {
        if (activity?.endsAt === undefined)
            return activity?.remaining ?? -1;
        const left = Math.max(0, Math.ceil((activity.endsAt - now) / 1000));
        return activity.duration === undefined ? left : Math.min(activity.duration, left);
    }

    function fraction(activity: var): real {
        if (activity?.progress !== undefined)
            return Math.max(0, Math.min(1, activity.progress));
        const left = remaining(activity);
        return left < 0 || !(activity.duration > 0) ? -1 : left / activity.duration;
    }

    function readout(activity: var): string {
        const seconds = Math.max(remaining(activity), elapsed(activity));
        if (seconds >= 0)
            return Duration.clock(seconds);
        return activity?.progress === undefined ? "" : `${Math.round(fraction(activity) * 100)}%`;
    }

    function tint(activity: var, calm: color): color {
        return ({ warning: Theme.warning, error: Theme.error })[activity?.tone] ?? calm;
    }

    SystemClock {
        id: clock
        enabled: root.readers > 0 && root.timed
        precision: SystemClock.Seconds
    }

    IpcHandler {
        target: "activity"

        function primary(): bool { return root.run(root.top?.id ?? "", "primary"); }
        function secondary(): bool { return root.run(root.top?.id ?? "", "secondary"); }
        function state(): string {
            return JSON.stringify(root.list.map(activity => ({ id: activity.id, label: activity.label, paused: activity.paused === true })));
        }
    }
}
