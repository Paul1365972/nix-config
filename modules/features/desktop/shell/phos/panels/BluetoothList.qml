pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.theme
import qs.components

ColumnLayout {
    id: root

    property bool discovering: false
    readonly property var devices: Bluetooth.devices.values.slice().sort((left, right) => (right.connected - left.connected) || (right.paired - left.paired) || left.name.localeCompare(right.name))

    spacing: 4
    onDiscoveringChanged: {
        if (Bluetooth.defaultAdapter?.enabled)
            Bluetooth.defaultAdapter.discovering = discovering;
    }

    Txt {
        visible: root.devices.length === 0
        text: Bluetooth.defaultAdapter?.enabled ? "Looking for devices…" : "Bluetooth is off"
        color: Theme.textMuted
    }

    Repeater {
        model: root.devices.slice(0, 9)

        Clickable {
            id: entry

            required property BluetoothDevice modelData

            Layout.fillWidth: true
            implicitHeight: 44
            radius: Theme.radiusSmall
            highlighted: modelData.connected
            highlightColor: Theme.surfaceHigh
            onClicked: {
                if (modelData.connected)
                    modelData.disconnect();
                else if (modelData.paired)
                    modelData.connect();
                else
                    modelData.pair();
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10

                Icon {
                    name: entry.modelData.icon.includes("audio") || entry.modelData.icon.includes("headset") ? "headphones" : entry.modelData.icon.includes("mouse") ? "mouse" : entry.modelData.icon.includes("keyboard") ? "keyboard" : entry.modelData.icon.includes("phone") ? "smartphone" : "bluetooth"
                    size: 18
                    color: entry.modelData.connected ? Theme.accent : Theme.text
                }

                Txt {
                    Layout.fillWidth: true
                    text: entry.modelData.name || entry.modelData.address
                    font.weight: entry.modelData.connected ? Font.DemiBold : Font.Normal
                }

                Txt {
                    text: entry.modelData.batteryAvailable ? `${Math.round(entry.modelData.battery * 100)}%` : entry.modelData.pairing || entry.modelData.state === BluetoothDeviceState.Connecting ? "…" : !entry.modelData.paired ? "Pair" : ""
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                }
            }
        }
    }
}
