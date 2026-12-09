pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.theme
import qs.components

ColumnLayout {
    id: root

    readonly property var devices: Bluetooth.devices.values.slice().sort((left, right) => (right.connected - left.connected) || (right.paired - left.paired) || left.name.localeCompare(right.name))

    spacing: 4
    Binding {
        target: Bluetooth.defaultAdapter
        property: "discovering"
        value: true
        when: Bluetooth.defaultAdapter?.enabled ?? false
    }

    Txt {
        visible: root.devices.length === 0
        text: Bluetooth.defaultAdapter?.enabled ? "Looking for devices…" : "Bluetooth is off"
        color: Theme.textMuted
    }

    Repeater {
        model: ScriptModel {
            values: root.devices.slice(0, 9)
        }

        DeviceRow {
            required property BluetoothDevice modelData

            label: modelData.name || modelData.address
            icon: modelData.connected ? "bluetooth_connected" : "bluetooth"
            highlighted: modelData.connected
            detail: {
                if (modelData.batteryAvailable)
                    return `${Math.round(modelData.battery * 100)}%`;
                if (modelData.pairing || modelData.state === BluetoothDeviceState.Connecting)
                    return "…";
                return modelData.paired ? "" : "Pair";
            }
            onClicked: {
                if (modelData.connected)
                    modelData.disconnect();
                else if (modelData.paired)
                    modelData.connect();
                else
                    modelData.pair();
            }
        }
    }
}
