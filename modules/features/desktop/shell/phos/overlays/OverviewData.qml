import QtQuick
import Quickshell
import Quickshell.Hyprland

QtObject {
    id: root

    readonly property var setAside: ({
        "special:terminal": { label: "Drop-down terminal", icon: "terminal" },
        "special:minimized": { label: "Minimised", icon: "minimize" }
    })
    readonly property var layoutEvents: ["openwindow", "closewindow", "movewindowv2", "changefloatingmode", "fullscreen"]

    readonly property int focusedId: Hyprland.focusedWorkspace?.id ?? 1
    readonly property var focusedFrame: frameOf(Hyprland.focusedMonitor)
    readonly property var windows: Hyprland.toplevels.values.map(describe).filter(window => window !== null)
    readonly property int count: Math.ceil(Math.max(5, focusedId, ...windows.map(window => window.workspaceId)) / 5) * 5
    readonly property var numbered: Array.from({ length: count }, (unused, index) => {
        const id = index + 1;
        const workspace = Hyprland.workspaces.values.find(candidate => candidate.id === id) ?? null;
        return {
            key: String(id),
            id: id,
            label: String(id),
            icon: "",
            special: false,
            focused: id === focusedId,
            frame: workspace?.monitor ? frameOf(workspace.monitor) : focusedFrame,
            windows: windows.filter(window => window.workspaceKey === String(id))
        };
    })
    readonly property var special: Object.keys(setAside).map(key => ({
        key: key,
        id: -1,
        label: setAside[key].label,
        icon: setAside[key].icon,
        special: true,
        focused: false,
        frame: focusedFrame,
        windows: windows.filter(window => window.workspaceKey === key)
    }))

    readonly property Connections events: Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            if (root.layoutEvents.includes(event.name))
                Hyprland.refreshToplevels();
        }
    }

    function frameOf(monitor: HyprlandMonitor): var {
        if (!monitor)
            return { x: 0, y: 0, width: 1600, height: 1000 };
        const turned = (monitor.lastIpcObject.transform ?? 0) % 2 === 1;
        const width = monitor.width / monitor.scale;
        const height = monitor.height / monitor.scale;
        return { x: monitor.x, y: monitor.y, width: turned ? height : width, height: turned ? width : height };
    }

    function describe(toplevel: HyprlandToplevel): var {
        const facts = toplevel.lastIpcObject;
        if (!facts.at || !facts.size || !toplevel.workspace)
            return null;
        return {
            address: toplevel.address.startsWith("0x") ? toplevel.address : `0x${toplevel.address}`,
            title: toplevel.title,
            application: facts.class ?? "",
            x: facts.at[0],
            y: facts.at[1],
            width: facts.size[0],
            height: facts.size[1],
            workspaceKey: toplevel.workspace.name,
            workspaceId: toplevel.workspace.id,
            active: toplevel.activated,
            source: toplevel.wayland
        };
    }

    function target(workspace: var): string {
        return workspace.special ? JSON.stringify(workspace.key) : String(workspace.id);
    }

    function refresh(): void {
        Hyprland.refreshMonitors();
        Hyprland.refreshToplevels();
    }

    function activate(workspace: var): void {
        if (workspace.special)
            Hyprland.dispatch(`hl.dsp.workspace.toggle_special(${JSON.stringify(workspace.key.replace("special:", ""))})`);
        else
            Hyprland.dispatch(`hl.dsp.focus({ workspace = ${workspace.id} })`);
    }

    function focus(window: var): void {
        if (window.workspaceKey === "special:minimized")
            Hyprland.dispatch(`hl.dsp.window.move({ window = "address:${window.address}", workspace = ${focusedId} })`);
        else
            Hyprland.dispatch(`hl.dsp.focus({ window = "address:${window.address}" })`);
    }

    function move(window: var, workspace: var): void {
        if (window.workspaceKey !== workspace.key)
            Hyprland.dispatch(`hl.dsp.window.move({ window = "address:${window.address}", workspace = ${target(workspace)}, follow = false })`);
    }
}
