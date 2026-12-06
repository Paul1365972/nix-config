pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.components

SearchOverlay {
    id: root

    readonly property string projectRoot: `${Quickshell.env("HOME")}/Programming/`
    property var projects: []
    property bool projectsLoaded: false
    property string calculation: ""
    property string calculated: ""

    readonly property string mode: query.startsWith("=") ? "calculate" : query.startsWith(">") ? "run" : query.startsWith("/") ? "projects" : "apps"
    readonly property string term: mode === "apps" ? query.trim() : query.slice(1).trim()

    results: {
        switch (mode) {
        case "calculate":
            return calculation && calculated === term ? [{ title: calculation, detail: "Enter copies the result", icon: "calculate" }] : [];
        case "run":
            return term ? [{ title: term, detail: "Run in a terminal", icon: "terminal" }] : [];
        case "projects":
            return projects.filter(path => matches(path.slice(projectRoot.length).toLowerCase(), term.toLowerCase())).slice(0, 40).map(path => {
                const parts = path.split("/");
                return { title: parts.pop(), detail: parts.pop(), icon: "folder_code", path };
            });
        default:
            return DesktopEntries.applications.values
                .filter(entry => !entry.noDisplay)
                .map(entry => ({ entry, rank: score(entry, term) }))
                .filter(item => item.rank > 0)
                .sort((left, right) => right.rank - left.rank || left.entry.name.localeCompare(right.entry.name))
                .slice(0, 40)
                .map(({ entry }) => ({ title: entry.name, detail: entry.comment || entry.genericName, image: entry.icon, id: entry.id }));
        }
    }

    function matches(text: string, pattern: string): bool {
        let position = 0;
        for (const character of pattern) {
            position = text.indexOf(character, position);
            if (position < 0)
                return false;
            position++;
        }
        return true;
    }

    function score(entry: DesktopEntry, pattern: string): real {
        const usage = Math.min(30, (Settings.launchCounts[entry.id] ?? 0) * 3);
        if (!pattern)
            return 1 + usage;
        const name = entry.name.toLowerCase();
        const lowered = pattern.toLowerCase();
        const extra = `${entry.genericName} ${entry.keywords} ${entry.comment}`.toLowerCase();
        let base = 0;
        if (name.startsWith(lowered))
            base = 100;
        else if (name.split(/[\s\-_.]/).some(word => word.startsWith(lowered)))
            base = 80;
        else if (name.includes(lowered))
            base = 60;
        else if (extra.includes(lowered))
            base = 35;
        else if (matches(name, lowered))
            base = 20;
        return base > 0 ? base + usage : 0;
    }

    name: "launcher"
    icon: mode === "calculate" ? "calculate" : mode === "run" ? "terminal" : mode === "projects" ? "folder_code" : "search"
    placeholder: "Search apps   ·   = calculate   ·   > run   ·   / projects"
    onSelected: (result, alternate) => {
        switch (mode) {
        case "calculate":
            Quickshell.execDetached(["wl-copy", "--", result.title]);
            break;
        case "run":
            Quickshell.execDetached(["uwsm", "app", "--", "kitty", "--hold", "sh", "-c", term]);
            break;
        case "projects":
            Quickshell.execDetached(alternate ? ["uwsm", "app", "--", "kitty", "--directory", result.path] : ["uwsm", "app", "--", "code", result.path]);
            break;
        default:
            Settings.countLaunch(result.id);
            Quickshell.execDetached(["uwsm", "app", "--", `${result.id}.desktop`]);
        }
    }

    readonly property string expression: mode === "calculate" ? term : ""

    onExpressionChanged: {
        if (expression) {
            if (!calculator.running)
                calculator.start(expression);
        } else {
            calculation = "";
        }
    }

    Process {
        id: calculator

        property string expression

        function start(text: string): void {
            expression = text;
            command = ["qalc", "--terse", "--", text];
            running = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                root.calculation = text.trim();
                root.calculated = calculator.expression;
            }
        }
        onExited: {
            if (root.expression && root.expression !== expression)
                start(root.expression);
        }
    }

    Process {
        running: root.mode === "projects" && !root.projectsLoaded

        command: ["find", "-L", root.projectRoot, "-mindepth", "2", "-maxdepth", "2", "-type", "d", "-not", "-name", ".*"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.projects = text.trim().split("\n").filter(line => line !== "").sort();
                root.projectsLoaded = true;
            }
        }
    }
}
