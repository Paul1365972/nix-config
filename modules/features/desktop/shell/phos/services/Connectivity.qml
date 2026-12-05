pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    readonly property var devices: Networking.devices?.values ?? []
    readonly property var wifi: devices.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property var wired: devices.find(device => device.type === DeviceType.Wired && device.connected) ?? null
    readonly property var networks: (wifi?.networks.values ?? []).slice().sort((left, right) => (right.connected - left.connected) || (right.signalStrength - left.signalStrength))
    readonly property var active: networks.find(network => network.connected) ?? null
    readonly property bool enabled: Networking.wifiEnabled

    readonly property string icon: wired ? "lan" : !enabled ? "wifi_off" : !active ? "signal_wifi_statusbar_not_connected" : signalIcon(active.signalStrength)
    readonly property string label: wired ? "Ethernet" : !enabled ? "Off" : active?.name ?? "Not connected"

    function toggle(): void {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    function signalIcon(strength: real): string {
        if (strength > 0.75) return "signal_wifi_4_bar";
        if (strength > 0.5) return "network_wifi_3_bar";
        if (strength > 0.25) return "network_wifi_2_bar";
        return "network_wifi_1_bar";
    }
}
