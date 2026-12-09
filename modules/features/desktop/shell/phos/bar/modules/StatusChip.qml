import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    readonly property bool showInlineBattery: Power.hasBattery && !Look.hasModule("battery")
    readonly property bool bluetoothOn: Bluetooth.defaultAdapter?.enabled ?? false
    readonly property bool bluetoothConnected: bluetoothOn && Bluetooth.devices.values.some(device => device.connected)
    readonly property color ink: highlighted ? Theme.accentText : Theme.barText

    implicitWidth: row.implicitWidth + padding * 2

    onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Icon {
            visible: Shell.keepAwake
            name: "coffee"
            size: 16
            filled: true
            color: root.highlighted ? Theme.accentText : Theme.warning
        }

        Icon {
            name: Connectivity.icon
            size: 16
            color: root.ink
        }

        Icon {
            name: root.bluetoothConnected ? "bluetooth_connected" : "bluetooth"
            size: 16
            opacity: root.bluetoothOn ? 1 : 0.25
            color: root.ink
        }

        Icon {
            name: Audio.icon
            size: 17
            color: root.ink
        }

        RowLayout {
            visible: root.showInlineBattery
            spacing: 3

            Icon {
                name: Power.icon
                size: 17
                color: Power.percent < 15 && !Power.charging ? Theme.error : root.ink
            }

            Readout {
                text: `${Power.percent}%`
                color: root.ink
                font.weight: Font.Normal
            }
        }
    }
}
