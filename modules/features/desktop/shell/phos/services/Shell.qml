pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import "../panels/Panels.js" as Panels
import "../overlays/Overlays.js" as Overlays

Singleton {
    id: root

    property string active: ""
    property ShellScreen screen
    property bool keepAwake: false
    property bool menuOpen: false
    property real menuX: 0
    property real menuY: 0
    property ShellScreen menuScreen
    property bool pickingWallpaper: false
    property string editTab: "presets"
    property string sessionChoice: ""

    readonly property var surfaces: Panels.list.concat(Overlays.list).filter(surface => !surface.always).map(surface => surface.name)
    readonly property bool overlayOpen: Overlays.list.some(surface => !surface.always && surface.name === active)
    readonly property bool powerSaving: PowerProfiles.profile === PowerProfile.PowerSaver
    readonly property alias now: clock.date
    readonly property ShellScreen focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null
    readonly property bool nightLight: Settings.nightLight === "on" || (Settings.nightLight === "auto" && (clock.hours >= 20 || clock.hours < 7))
    readonly property string nightLightLabel: Settings.nightLight === "auto" ? (nightLight ? "Auto, on" : "Auto, off") : Settings.nightLight === "on" ? "On" : "Off"

    function isOpen(name: string, targetScreen: ShellScreen): bool {
        return active === name && screen === targetScreen;
    }

    function close(): void {
        pickingWallpaper = false;
        active = "";
        closeMenu();
    }

    function back(): void {
        if (active === "wallpapers" && pickingWallpaper)
            openEdit(screen, editTab);
        else
            close();
    }

    function open(name: string, targetScreen: ShellScreen): void {
        closeMenu();
        if (isOpen(name, targetScreen))
            return;
        pickingWallpaper = active === "edit" && name === "wallpapers";
        screen = targetScreen;
        active = name;
    }

    function toggle(name: string, targetScreen: ShellScreen): void {
        if (isOpen(name, targetScreen))
            close();
        else
            open(name, targetScreen);
    }

    function openSession(targetScreen: ShellScreen, choice: string): void {
        sessionChoice = choice;
        open("session", targetScreen);
    }

    function openEdit(targetScreen: ShellScreen, tab: string): void {
        editTab = tab;
        open("edit", targetScreen ?? focusedScreen);
    }

    function openMenu(targetScreen: ShellScreen, x: real, y: real): void {
        close();
        menuScreen = targetScreen ?? focusedScreen;
        menuX = x;
        menuY = y;
        menuOpen = true;
    }

    function closeMenu(): void {
        menuOpen = false;
    }

    function cycleNightLight(): void {
        Settings.nightLight = Settings.nightLight === "auto" ? "on" : Settings.nightLight === "on" ? "off" : "auto";
    }

    Connections {
        target: Quickshell
        function onScreensChanged(): void {
            if (root.active && !Quickshell.screens.includes(root.screen))
                root.close();
            if (root.menuOpen && !Quickshell.screens.includes(root.menuScreen))
                root.closeMenu();
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Process {
        command: ["hyprsunset", "--temperature", "4200"]
        running: root.nightLight
    }

    IpcHandler {
        target: "shell"
        function toggle(name: string): string {
            if (!root.surfaces.includes(name))
                return `unknown surface, the shell has: ${root.surfaces.join(", ")}`;
            root.toggle(name, root.focusedScreen);
            return "";
        }
        function edit(tab: string): void { root.openEdit(root.focusedScreen, tab); }
        function close(): void { root.close(); }
        function resume(): void {
            Brightness.refresh();
            Displays.resume();
            Hyprland.refreshMonitors();
            Occlusion.refresh();
        }
    }
}
