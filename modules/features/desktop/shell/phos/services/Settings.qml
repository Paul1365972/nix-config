pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property bool isGreeter: Boolean(Quickshell.env("GREETER_USER"))

    property alias wallpaperTransition: settings.wallpaperTransition
    property alias showWidgets: settings.showWidgets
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
        path: isGreeter ? "" : `${Quickshell.env("HOME")}/.local/state/phos/settings.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: {
            if (!isGreeter)
                writeAdapter();
        }
        onLoadFailed: error => {
            if (!isGreeter && error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: settings
            property string wallpaperTransition: "auto"
            property bool showWidgets: true
            property bool doNotDisturb: false
            property var launchCounts: ({})
            property string weatherLocation: ""
            property string nightLight: "auto"
        }
    }
}
