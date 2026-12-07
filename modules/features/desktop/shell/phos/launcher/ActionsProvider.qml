pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services
import "Actions.js" as Actions
import "Match.js" as Match

LauncherProvider {
    id: root

    readonly property var services: ({
        Shell: Shell,
        Settings: Settings,
        Look: Look,
        Session: Session,
        Capture: Capture,
        Displays: Displays,
        Tailscale: Tailscale,
        Deploy: Deploy,
        Health: Health,
        InputMode: InputMode,
        Hardware: Hardware,
        Firmware: Firmware,
        Equalizer: Equalizer,
        Pomodoro: Pomodoro,
        Shelf: Shelf,
        Picture: Picture,
        Stage: stage,
        Editor: editor,
        Surface: surface,
        Exec: exec
    })
    readonly property bool searching: asked && term !== ""
    readonly property var catalogue: asked ? Actions.all(services) : []

    onSearchingChanged: {
        Tailscale.readers += searching ? 1 : -1;
        Health.readers += searching ? 1 : -1;
    }
    Component.onDestruction: {
        Tailscale.readers -= searching ? 1 : 0;
        Health.readers -= searching ? 1 : 0;
    }

    results: term === "" ? [] : catalogue
        .map(action => ({ action: action, rank: Match.score(term, action.label, action.keywords) }))
        .filter(candidate => candidate.rank > 0)
        .sort((left, right) => right.rank - left.rank)
        .slice(0, 12)
        .map(candidate => ({
            title: candidate.action.label,
            detail: stateOf(candidate.action),
            icon: candidate.action.icon,
            tag: candidate.action.tag ?? "Action",
            action: candidate.action,
            rank: candidate.rank
        }))

    function member(path: string): var {
        const parts = path.split(".");
        return { owner: services[parts[0]], name: parts[1] };
    }

    function stateOf(action: var): string {
        const path = action.state ?? action.run;
        if (typeof path !== "string")
            return "";
        const target = member(path);
        const value = target.owner[target.name];
        return typeof value === "boolean" ? (value ? "On" : "Off") : typeof value === "string" ? value : "";
    }

    function activate(result: var, alternate: bool): void {
        const action = result.action;
        if (typeof action.run !== "string") {
            Quickshell.execDetached(["qs", "ipc", "--pid", String(Quickshell.processId), "call", ...action.run]);
            return;
        }
        const target = member(action.run);
        if (typeof target.owner[target.name] === "function")
            target.owner[target.name](...(action.arguments ?? []));
        else
            target.owner[target.name] = !target.owner[target.name];
    }

    QtObject {
        id: editor

        function tab(key: string): void {
            Shell.openEdit(Shell.focusedScreen, key);
        }

        function module(id: string): void {
            tab("bar");
            Edit.selectModule(id);
        }

        function widget(id: string): void {
            tab("widgets");
            Edit.selectWidget(id);
        }
    }

    QtObject {
        id: stage

        function note(): void {
            Look.setWidgetVisible("notes", true);
            Notes.add("");
        }
    }

    QtObject {
        id: surface

        function toggle(name: string): void {
            Shell.toggle(name, Shell.focusedScreen);
        }
    }

    QtObject {
        id: exec

        function detached(command: var): void {
            Quickshell.execDetached(command);
        }
    }
}
