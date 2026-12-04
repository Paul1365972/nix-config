pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var actions: [
        { key: "lock", label: "Lock", icon: "lock", command: ["loginctl", "lock-session"] },
        { key: "suspend", label: "Sleep", icon: "bedtime", command: ["systemctl", "suspend"] },
        { key: "logout", label: "Log out", icon: "logout", command: ["uwsm", "stop"] },
        { key: "windows", label: "Windows", icon: "sports_esports", command: ["systemctl", "reboot", "--boot-loader-entry=auto-windows"] },
        { key: "reboot", label: "Restart", icon: "restart_alt", command: ["systemctl", "reboot"] },
        { key: "poweroff", label: "Shut down", icon: "power_settings_new", command: ["systemctl", "poweroff"] }
    ]

    function run(key: string): void {
        const action = actions.find(candidate => candidate.key === key);
        if (!action)
            return;
        Panels.closeAll();
        Quickshell.execDetached(action.command);
    }
}
