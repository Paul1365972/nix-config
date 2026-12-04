import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs.theme
import qs.services
import qs.components

Clickable {
    id: root

    implicitWidth: row.implicitWidth + 20
    implicitHeight: 30
    highlightColor: Theme.surfaceHigh
    restColor: Qt.alpha(Theme.surfaceHigh, 0.7)
    onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: 9

        Icon {
            visible: Panels.caffeine
            name: "coffee"
            size: 17
            color: Theme.warning
        }

        Icon {
            name: Connectivity.icon
            size: 17
        }

        Icon {
            visible: Bluetooth.defaultAdapter?.enabled ?? false
            name: Bluetooth.devices.values.some(device => device.connected) ? "bluetooth_connected" : "bluetooth"
            size: 17
        }

        Icon {
            name: Audio.icon
            size: 18
        }

        Battery {}
    }

    component Battery: RowLayout {
        readonly property UPowerDevice device: UPower.displayDevice
        readonly property real level: device?.percentage ?? 0
        readonly property bool charging: device?.state === UPowerDeviceState.Charging || device?.state === UPowerDeviceState.FullyCharged

        visible: device?.isLaptopBattery ?? false
        spacing: 3

        Icon {
            name: parent.charging ? "battery_charging_full" : parent.level < 0.1 ? "battery_alert" : parent.level > 0.95 ? "battery_full" : `battery_${Math.round(parent.level * 6)}_bar`
            size: 18
            rotation: 90
            color: parent.level < 0.15 && !parent.charging ? Theme.error : Theme.text
        }

        Txt {
            text: `${Math.round(parent.level * 100)}%`
            font.pixelSize: Theme.fontSmall + 1
        }
    }
}
