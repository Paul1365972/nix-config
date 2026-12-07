pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property int readers: 0
    property int watchers: 0
    property var days: []
    property bool answered: false
    property string failure: ""

    readonly property string endpoint: Quickshell.env("ACTIVITYWATCH_URL") || "http://localhost:5600"
    readonly property var fallbackClasses: [
        [["Code"], { type: "regex", regex: "kitty|code|zed|nvim|jetbrains|github|gitlab", ignore_case: true }],
        [["Web"], { type: "regex", regex: "firefox|chromium|chrome|zen|brave", ignore_case: true }],
        [["Talk"], { type: "regex", regex: "discord|vesktop|telegram|signal|element|thunderbird|slack|zoom", ignore_case: true }],
        [["Media"], { type: "regex", regex: "mpv|vlc|spotify|youtube|netflix|twitch|steam", ignore_case: true }]
    ]

    readonly property var today: days[days.length - 1] ?? ({ seconds: 0, applications: [], categories: [] })
    readonly property int todaySeconds: today.seconds
    readonly property int averageSeconds: {
        const earlier = days.slice(0, -1).filter(day => day.seconds > 0);
        return earlier.length > 0 ? earlier.reduce((total, day) => total + day.seconds, 0) / earlier.length : 0;
    }

    onWatchersChanged: {
        if (watchers > 0)
            refresh();
    }

    function format(seconds: int): string {
        const minutes = Math.floor(seconds / 60);
        return minutes < 60 ? `${minutes}m` : `${Math.floor(minutes / 60)}h ${String(minutes % 60).padStart(2, "0")}m`;
    }

    function application(identifier: string): var {
        const entry = DesktopEntries.heuristicLookup(identifier);
        return { name: entry?.name || identifier, icon: Quickshell.iconPath(entry?.icon || identifier, true) };
    }

    function ask(method: string, path: string, body: var, answer: var): void {
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE)
                return;
            let parsed = null;
            try {
                parsed = JSON.parse(request.responseText);
            } catch (error) {}
            answer(request.status, parsed);
        };
        request.open(method, `${endpoint}/api/0/${path}`);
        request.setRequestHeader("Content-Type", "application/json");
        request.send(body === null ? undefined : JSON.stringify(body));
    }

    function classes(stored: var): var {
        const own = (Array.isArray(stored) ? stored : [])
            .filter(category => category.rule?.type === "regex" && category.rule.regex)
            .map(category => [category.name, category.rule]);
        return own.length > 0 ? own : fallbackClasses;
    }

    function periods(): var {
        const now = new Date();
        const starts = [];
        for (let offset = 6; offset >= -1; offset--)
            starts.push(new Date(now.getFullYear(), now.getMonth(), now.getDate() - offset));
        return starts.slice(0, -1).map((start, index) => ({ start: start, end: starts[index + 1] }));
    }

    function grouped(events: var, key: var): var {
        const totals = {};
        for (const event of events)
            totals[key(event.data)] = (totals[key(event.data)] ?? 0) + event.duration;
        return Object.keys(totals).map(name => ({ name: name, seconds: totals[name] })).sort((left, right) => right.seconds - left.seconds);
    }

    function refresh(): void {
        ask("GET", "settings/classes", null, (status, stored) => {
            if (status === 0) {
                root.answered = false;
                root.failure = "ActivityWatch does not answer";
                return;
            }
            const spans = periods();
            // ActivityWatch's query strings take regex backslashes unescaped, where JSON doubles them.
            const rules = JSON.stringify(classes(stored)).replace(/\\\\/g, "\\");
            ask("POST", "query/", {
                timeperiods: spans.map(span => `${span.start.toISOString()}/${span.end.toISOString()}`),
                query: [
                    'events = flood(query_bucket(find_bucket("aw-watcher-window_")));',
                    'present = flood(query_bucket(find_bucket("aw-watcher-afk_")));',
                    'present = filter_keyvals(present, "status", ["not-afk"]);',
                    'events = filter_period_intersect(events, present);',
                    `events = categorize(events, ${rules});`,
                    'RETURN = { "seconds": sum_durations(events), "applications": merge_events_by_keys(events, ["app"]), "categories": merge_events_by_keys(events, ["$category"]) };'
                ]
            }, (code, results) => {
                root.answered = code === 200 && Array.isArray(results);
                root.failure = root.answered ? "" : "ActivityWatch has no window and idle watcher data";
                if (!root.answered)
                    return;
                root.days = results.map((result, index) => ({
                    label: spans[index].start.toLocaleDateString(Qt.locale(), "ddd"),
                    date: spans[index].start.toLocaleDateString(Qt.locale(), "dddd, d MMMM"),
                    seconds: Math.round(result.seconds),
                    applications: grouped(result.applications, data => data.app),
                    categories: grouped(result.categories, data => data.$category[0])
                }));
            });
        });
    }

    Timer {
        interval: (root.watchers > 0 ? 1 : 5) * 60 * 1000
        running: root.readers + root.watchers > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
