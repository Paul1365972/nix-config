pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    property string active
    property ShellScreen screen
    property bool keepAwake: false
    readonly property bool powerSaving: PowerProfiles.profile === PowerProfile.PowerSaver

    readonly property alias now: clock.date
    readonly property ShellScreen focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null

    readonly property bool nightLight: Settings.nightLight === "on" || (Settings.nightLight === "auto" && (clock.hours >= 20 || clock.hours < 7))
    readonly property string nightLightLabel: Settings.nightLight === "auto" ? (nightLight ? "Auto, on" : "Auto, off") : Settings.nightLight === "on" ? "On" : "Off"

    function toggle(name: string, targetScreen: ShellScreen): void {
        const closing = active === name && screen === targetScreen;
        screen = targetScreen;
        active = closing ? "" : name;
    }

    function cycleNightLight(): void {
        Settings.nightLight = Settings.nightLight === "auto" ? "on" : Settings.nightLight === "on" ? "off" : "auto";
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
        function toggle(name: string): void { root.toggle(name, root.focusedScreen); }
        function close(): void { root.active = ""; }
    }
}
