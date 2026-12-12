pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.theme
import qs.components

ColumnLayout {
    id: root

    readonly property var devices: (Bluetooth.defaultAdapter?.enabled ? Bluetooth.defaultAdapter.devices.values.slice() : []).sort((left, right) => (right.connected - left.connected) || (right.paired - left.paired) || left.name.localeCompare(right.name))

    spacing: 4
    Binding {
        target: Bluetooth.defaultAdapter
        property: "discovering"
        value: true
        when: Bluetooth.defaultAdapter?.enabled ?? false
    }

    Txt {
        visible: root.devices.length === 0
        text: !Bluetooth.defaultAdapter ? "No Bluetooth adapter" : Bluetooth.defaultAdapter.enabled ? "Looking for devices…" : "Bluetooth is off"
        color: Theme.textMuted
    }

    Repeater {
        model: ScriptModel {
            values: root.devices
        }

        DeviceRow {
            id: row
            required property BluetoothDevice modelData
            property string failure: ""
            property bool pairingRequested: false
            property bool connecting: false

            Connections {
                target: row.modelData
                function onStateChanged(): void {
                    if (row.modelData.connected)
                        row.failure = "";
                    if (row.connecting && row.modelData.state === BluetoothDeviceState.Disconnected)
                        row.failure = "Connection failed";
                    row.connecting = row.modelData.state === BluetoothDeviceState.Connecting;
                }
                function onPairingChanged(): void {
                    if (row.pairingRequested && !row.modelData.pairing && !row.modelData.paired)
                        row.failure = "Pairing failed";
                    row.pairingRequested = row.modelData.pairing;
                }
                function onPairedChanged(): void {
                    if (row.modelData.paired)
                        row.failure = "";
                }
            }

            enabled: modelData.state !== BluetoothDeviceState.Connecting && modelData.state !== BluetoothDeviceState.Disconnecting
            label: modelData.name || modelData.address
            icon: modelData.connected ? "bluetooth_connected" : "bluetooth"
            highlighted: modelData.connected
            detail: {
                if (modelData.pairing)
                    return "Cancel pairing";
                if (modelData.state === BluetoothDeviceState.Connecting)
                    return "Connecting…";
                if (modelData.state === BluetoothDeviceState.Disconnecting)
                    return "Disconnecting…";
                if (row.failure)
                    return row.failure;
                if (modelData.batteryAvailable)
                    return `${Math.round(modelData.battery * 100)}%`;
                return modelData.connected ? "Connected" : modelData.paired ? "Connect" : "Pair";
            }
            onClicked: {
                row.failure = "";
                if (modelData.pairing) {
                    row.pairingRequested = false;
                    modelData.cancelPair();
                } else if (modelData.connected)
                    modelData.disconnect();
                else if (modelData.paired)
                    modelData.connect();
                else
                    modelData.pair();
            }
        }
    }
}
