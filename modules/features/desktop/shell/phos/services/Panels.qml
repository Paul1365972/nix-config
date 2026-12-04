pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root

    property string overlay: ""
    property string popout: ""
    property string popoutScreen: ""
    property bool caffeine: false

    readonly property ShellScreen focusedScreen: Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null

    function toggleOverlay(name: string): void {
        popout = "";
        overlay = overlay === name ? "" : name;
    }

    function togglePopout(name: string, screenName: string): void {
        overlay = "";
        if (popout === name && popoutScreen === screenName) {
            popout = "";
        } else {
            popoutScreen = screenName;
            popout = name;
        }
    }

    function closeAll(): void {
        overlay = "";
        popout = "";
    }

    IpcHandler {
        target: "shell"

        function toggle(name: string): void {
            if (["settings", "calendar", "media"].includes(name))
                root.togglePopout(name, root.focusedScreen?.name ?? "");
            else
                root.toggleOverlay(name);
        }

        function close(): void {
            root.closeAll();
        }
    }
}
