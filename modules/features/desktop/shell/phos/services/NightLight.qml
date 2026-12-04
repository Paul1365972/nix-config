pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string mode: Settings.nightLight
    readonly property bool scheduled: clock.hours >= 20 || clock.hours < 7
    readonly property bool active: mode === "on" || (mode === "auto" && scheduled)
    readonly property string label: mode === "auto" ? (active ? "Auto, on" : "Auto, off") : mode === "on" ? "On" : "Off"

    function cycle(): void {
        Settings.nightLight = mode === "auto" ? "on" : mode === "on" ? "off" : "auto";
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Process {
        command: ["hyprsunset", "--temperature", "4200"]
        running: root.active
    }
}
