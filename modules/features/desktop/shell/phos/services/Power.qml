pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.theme

Singleton {
    id: root

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property var profiles: ({
        saver: PowerProfile.PowerSaver,
        balanced: PowerProfile.Balanced,
        boost: PowerProfile.Performance
    })

    readonly property bool hasBattery: (battery?.ready ?? false) && battery.isLaptopBattery
    readonly property int percent: hasBattery ? Math.round(battery.percentage * 100) : 100
    readonly property bool plugged: !UPower.onBattery
    readonly property bool charging: hasBattery && battery.state === UPowerDeviceState.Charging
    readonly property bool full: hasBattery && (battery.state === UPowerDeviceState.FullyCharged || (plugged && percent >= 99))
    readonly property int timeMinutes: !hasBattery ? 0 : Math.round((charging ? battery.timeToFull : plugged ? 0 : battery.timeToEmpty) / 60)
    readonly property real drawWatts: hasBattery ? Math.abs(battery.changeRate) : 0
    readonly property string statusText: {
        if (!hasBattery)
            return "On mains power";
        if (full)
            return "Fully charged";
        if (charging)
            return timeMinutes > 0 ? `Charging · ${formatDuration(timeMinutes)} to full` : "Charging";
        if (plugged)
            return "Plugged in · not charging";
        return timeMinutes > 0 ? `${formatDuration(timeMinutes)} left` : "On battery";
    }
    readonly property string icon: {
        if (!hasBattery)
            return "power";
        if (charging)
            return "battery_charging_full";
        if (percent >= 95)
            return "battery_full";
        if (percent < 10)
            return "battery_alert";
        return `battery_${Math.max(1, Math.round(percent * 0.06))}_bar`;
    }
    readonly property int tierIndex: tierFor(percent, plugged)
    readonly property string tierWord: wordFor(percent, plugged)

    readonly property string powerMode: PowerProfiles.profile === PowerProfile.PowerSaver ? "saver"
        : PowerProfiles.profile === PowerProfile.Performance ? "boost" : "balanced"
    readonly property bool hasBoost: PowerProfiles.hasPerformanceProfile
    readonly property var modes: [
        { key: "saver", label: "Saver", icon: "energy_savings_leaf" },
        { key: "balanced", label: "Balanced", icon: "balance" },
        { key: "boost", label: "Boost", icon: "bolt" }
    ].filter(mode => mode.key !== "boost" || hasBoost)
    readonly property var currentMode: modes.find(mode => mode.key === powerMode) ?? modes[1]

    function tierFor(pct: int, isPlugged: bool): int {
        if (pct >= 100 && isPlugged)
            return 0;
        return pct >= 85 ? 1 : pct >= 60 ? 2 : pct >= 35 ? 3 : pct >= 20 ? 4 : 5;
    }

    function wordFor(pct: int, isPlugged: bool): string {
        return Theme.look.gaugeWords[tierFor(pct, isPlugged)];
    }

    function formatDuration(minutes: int): string {
        const total = Math.max(1, minutes);
        return total < 60 ? `${total} min` : `${Math.floor(total / 60)} h ${String(total % 60).padStart(2, "0")} min`;
    }

    function forecastFor(targetPct: int): string {
        if (!hasBattery)
            return "No battery";
        if (targetPct === percent)
            return "Right now";
        const rising = targetPct > percent;
        if (!plugged && rising)
            return "Needs a charger";
        if (plugged && !rising)
            return "Already past this";
        if (timeMinutes <= 0)
            return plugged && !charging ? "Holding charge" : "Estimating…";
        const span = Math.max(1, rising ? 100 - percent : percent);
        return `In about ${formatDuration(Math.round(timeMinutes * Math.abs(targetPct - percent) / span))}`;
    }

    function setPowerMode(mode: string): void {
        if (profiles[mode] === undefined || (mode === "boost" && !hasBoost))
            return;
        PowerProfiles.profile = profiles[mode];
    }

    function cyclePowerMode(): void {
        setPowerMode(modes[(modes.indexOf(currentMode) + 1) % modes.length].key);
    }
}
