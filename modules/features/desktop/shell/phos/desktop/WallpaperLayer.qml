pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.theme
import qs.services

Item {
    id: root

    required property ShellScreen screen
    property bool animated: true

    property bool browsing: false
    property int serial: 0
    property int settledSerial: 0
    property string settledPath: ""

    readonly property bool imageShown: settledPath !== ""

    function motionFor(path: string, soft: bool): string {
        if (path === "" || !imageShown || Shell.powerSaving)
            return "cut";
        return soft ? "fade" : "scan";
    }

    function present(path: string, motion: string): void {
        while (panes.count > 0 && panes.get(0).serial < settledSerial)
            panes.remove(0);
        serial++;
        panes.append({ serial: serial, path: path, motion: motion, beam: Theme.accent.toString() });
    }

    function settle(paneSerial: int, path: string): void {
        if (paneSerial <= settledSerial)
            return;
        settledSerial = paneSerial;
        settledPath = path;
    }

    function show(path: string): void {
        const soft = Wallpapers.previewing || browsing;
        browsing = Wallpapers.previewing;
        present(path, motionFor(path, soft));
    }

    function flourish(): void {
        if (motionFor(Wallpapers.shownPath, false) === "scan")
            present(Wallpapers.shownPath, "scan");
    }

    Component.onCompleted: {
        browsing = Wallpapers.previewing;
        present(Wallpapers.shownPath, "cut");
    }

    Connections {
        target: Wallpapers
        function onShownPathChanged(): void { root.show(Wallpapers.shownPath); }
        function onCommitted(): void { root.flourish(); }
    }

    Repeater {
        model: ListModel {
            id: panes
        }

        WallpaperPane {
            required property int serial

            anchors.fill: parent
            screen: root.screen
            covered: serial < root.settledSerial
            playing: root.animated
            onSettledChanged: {
                if (settled)
                    root.settle(serial, path);
            }
            Component.onCompleted: {
                if (settled)
                    root.settle(serial, path);
            }
        }
    }
}
