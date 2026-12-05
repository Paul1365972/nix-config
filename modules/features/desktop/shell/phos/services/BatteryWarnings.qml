import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Scope {
    id: root

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property bool discharging: (battery?.ready ?? false) && battery.isLaptopBattery && battery.state === UPowerDeviceState.Discharging
    readonly property int percent: Math.round((battery?.percentage ?? 1) * 100)
    readonly property list<int> levels: [20, 10, 5]
    property int lastWarnedLevel: 101

    onDischargingChanged: {
        if (!discharging)
            lastWarnedLevel = 101;
        warnIfLow();
    }
    onPercentChanged: warnIfLow()

    function warnIfLow(): void {
        if (!discharging)
            return;
        const level = Math.min(...levels.filter(candidate => percent <= candidate));
        if (!isFinite(level) || level >= lastWarnedLevel)
            return;
        lastWarnedLevel = level;
        const critical = level === levels[levels.length - 1];
        notification.command = ["notify-send", "--app-name", "Battery", "--icon", critical ? "battery-caution" : "battery-low", "--urgency", critical ? "critical" : "normal", `Battery at ${percent}%`, critical ? "Plug in now; the laptop goes to sleep at 2%." : "Plug in soon."];
        notification.running = true;
    }

    Process {
        id: notification
    }
}
