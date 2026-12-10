pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland

Singleton {
    id: root

    property bool homeRequested: true
    property string view: "apps"

    readonly property list<Toplevel> windows: ToplevelManager.toplevels.values
    readonly property bool homeActive: homeRequested || windows.length === 0

    function toggleHome(): void {
        view = "apps";
        homeRequested = !homeRequested;
    }

    function back(): void {
        if (view === "apps")
            homeRequested = false;
        else
            view = "apps";
    }

    function show(window: Toplevel): void {
        homeRequested = false;
        window.activate();
    }

    function run(entry: var): void {
        if (entry.view) {
            view = entry.view;
        } else if (entry.command) {
            Quickshell.execDetached(entry.command);
        } else {
            homeRequested = false;
            const window = windows.find(candidate => candidate.appId === entry.appId);
            if (window)
                window.activate();
            else
                Quickshell.execDetached(["systemctl", "--user", "start", entry.unit]);
        }
    }
}
