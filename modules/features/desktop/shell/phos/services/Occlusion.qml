pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    property int revision: 0

    function covered(screen: ShellScreen, rect: var): bool {
        void revision;
        if (!screen)
            return false;
        const monitor = Hyprland.monitorFor(screen);
        const wsId = monitor?.activeWorkspace?.id ?? -1;
        if (wsId < 0)
            return false;
        const monX = monitor?.x ?? 0;
        const monY = monitor?.y ?? 0;
        const rx = monX + rect.x;
        const ry = monY + rect.y;
        const rw = rect.width;
        const rh = rect.height;

        for (const top of Hyprland.toplevels.values) {
            if (!top || top.workspace?.id !== wsId)
                continue;
            const ipc = top.lastIpcObject;
            if (!ipc || ipc.mapped === false || ipc.hidden === true)
                continue;
            if (!ipc.floating)
                return true;
            const at = ipc.at;
            const sz = ipc.size;
            if (!at || !sz)
                continue;
            if (at[0] < rx + rw && at[0] + sz[0] > rx && at[1] < ry + rh && at[1] + sz[1] > ry)
                return true;
        }
        return false;
    }

    Timer {
        id: debounce
        interval: 60
        onTriggered: {
            Hyprland.refreshToplevels();
            root.revision++;
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            const name = event.name;
            if (name === "openlayer" || name === "closelayer" || name === "screencast")
                return;
            debounce.restart();
        }
    }

    Component.onCompleted: debounce.restart()
}
