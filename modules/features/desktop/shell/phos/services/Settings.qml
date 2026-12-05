pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property alias theme: settings.theme
    property alias wallpaper: settings.wallpaper
    property alias accentFromWallpaper: settings.accentFromWallpaper
    property alias doNotDisturb: settings.doNotDisturb
    property alias launchCounts: settings.launchCounts
    property alias weatherLocation: settings.weatherLocation
    property alias nightLight: settings.nightLight

    function countLaunch(id: string): void {
        const counts = Object.assign({}, settings.launchCounts);
        counts[id] = (counts[id] ?? 0) + 1;
        settings.launchCounts = counts;
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.local/state/phos/settings.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: settings
            property string theme: "midnight"
            property string wallpaper: ""
            property bool accentFromWallpaper: false
            property bool doNotDisturb: false
            property var launchCounts: ({})
            property string weatherLocation: ""
            property string nightLight: "auto"
        }
    }
}
