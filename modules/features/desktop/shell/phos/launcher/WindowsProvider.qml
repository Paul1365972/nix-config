import QtQuick
import Quickshell
import Quickshell.Hyprland
import "Match.js" as Match

LauncherProvider {
    id: root

    readonly property var setAside: ({ "special:terminal": "Drop-down terminal", "special:minimized": "Minimised" })
    readonly property var windows: Hyprland.toplevels.values.filter(toplevel => toplevel.workspace !== null).map(toplevel => {
        const application = toplevel.lastIpcObject.class ?? "";
        return {
            address: toplevel.address.startsWith("0x") ? toplevel.address : `0x${toplevel.address}`,
            title: toplevel.title,
            application: application,
            icon: DesktopEntries.heuristicLookup(application)?.icon || application,
            workspace: toplevel.workspace.name,
            place: setAside[toplevel.workspace.name] ?? `Workspace ${toplevel.workspace.name}`
        };
    })

    hint: "No window matches"
    results: !asked || (!exclusive && term.length < 2) ? [] : windows
        .map(window => ({ window: window, rank: Math.max(Match.score(term, window.title, ""), Match.score(term, window.application, "")) }))
        .filter(candidate => candidate.rank > 0)
        .sort((left, right) => right.rank - left.rank)
        .map(candidate => ({
            title: candidate.window.title || candidate.window.application,
            detail: `${candidate.window.application} · ${candidate.window.place}`,
            image: candidate.window.icon,
            tag: "Window",
            window: candidate.window,
            rank: candidate.rank
        }))

    onAskedChanged: {
        if (asked)
            Hyprland.refreshToplevels();
    }

    function activate(result: var, alternate: bool): void {
        const target = `window = "address:${result.window.address}"`;
        if (alternate || result.window.workspace === "special:minimized")
            Hyprland.dispatch(`hl.dsp.window.move({ ${target}, workspace = ${Hyprland.focusedWorkspace?.id ?? 1} })`);
        Hyprland.dispatch(`hl.dsp.focus({ ${target} })`);
    }
}
