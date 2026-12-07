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
    property alias notificationBurstMuting: settings.notificationBurstMuting

    function countLaunch(id: string): void {
        const counts = Object.assign({}, settings.launchCounts);
        counts[id] = (counts[id] ?? 0) + 1;
        settings.launchCounts = counts;
    }

    StateFile {
        name: "settings"
        stored: !isGreeter

        JsonAdapter {
            id: settings
            property string wallpaperTransition: "auto"
            property bool showWidgets: true
            property bool doNotDisturb: false
            property var launchCounts: ({})
            property string weatherLocation: ""
            property string nightLight: "auto"
            property bool notificationBurstMuting: false
        }
    }
}
