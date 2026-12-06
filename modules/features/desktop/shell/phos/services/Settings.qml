pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property bool isGreeter: Boolean(Quickshell.env("GREETER_USER"))

    property alias rice: settings.rice
    property alias wallpapers: settings.wallpapers
    property alias lockWallpapers: settings.lockWallpapers
    property alias accentFromWallpaper: settings.accentFromWallpaper
    property alias wallpaperTransition: settings.wallpaperTransition
    property alias tsukiParchment: settings.tsukiParchment
    property alias sekaiGroup: settings.sekaiGroup
    property alias sekaiDark: settings.sekaiDark
    property alias barEdge: settings.barEdge
    property alias barModulesOff: settings.barModulesOff
    property alias showWidgets: settings.showWidgets
    property alias doNotDisturb: settings.doNotDisturb
    property alias launchCounts: settings.launchCounts
    property alias weatherLocation: settings.weatherLocation
    property alias nightLight: settings.nightLight

    function setWallpaper(path: string): void {
        settings.wallpapers = Object.assign({}, settings.wallpapers, { [settings.rice]: path });
    }

    function setLockWallpaper(path: string): void {
        settings.lockWallpapers = Object.assign({}, settings.lockWallpapers, { [settings.rice]: path });
    }

    function isBarModuleHidden(id: string): bool {
        return (settings.barModulesOff ?? []).includes(id);
    }

    function toggleBarModule(id: string): void {
        const list = (settings.barModulesOff ?? []).slice();
        const idx = list.indexOf(id);
        if (idx >= 0)
            list.splice(idx, 1);
        else
            list.push(id);
        settings.barModulesOff = list;
    }

    function countLaunch(id: string): void {
        const counts = Object.assign({}, settings.launchCounts);
        counts[id] = (counts[id] ?? 0) + 1;
        settings.launchCounts = counts;
    }

    FileView {
        path: isGreeter
            ? "/var/lib/phos-greeter/settings.json"
            : `${Quickshell.env("HOME")}/.local/state/phos/settings.json`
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
            property string rice: "studio"
            property var wallpapers: ({
                higan: `${Quickshell.env("HOME")}/Pictures/Wallpapers/higan.jpg`,
                tsuki: `${Quickshell.env("HOME")}/Pictures/Wallpapers/tsuki.png`
            })
            property var lockWallpapers: ({})
            property bool accentFromWallpaper: false
            property string wallpaperTransition: "auto"
            property bool tsukiParchment: false
            property string sekaiGroup: "plum"
            property bool sekaiDark: false
            property string barEdge: "auto"
            property var barModulesOff: []
            property bool showWidgets: true
            property bool doNotDisturb: false
            property var launchCounts: ({})
            property string weatherLocation: ""
            property string nightLight: "auto"
        }
    }
}
