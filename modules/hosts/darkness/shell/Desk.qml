pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland

Singleton {
    id: root

    property bool homeRequested: true
    property string view: "apps"
    property bool keyboard: true
    property point pointer

    readonly property list<Toplevel> windows: ToplevelManager.toplevels.values
    readonly property bool homeActive: homeRequested || windows.length === 0

    // Qt repeats hover events for a resting pointer whenever the scene changes.
    function pointerMoved(position: point): bool {
        if (position.x === pointer.x && position.y === pointer.y)
            return false;
        pointer = position;
        keyboard = false;
        return true;
    }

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
