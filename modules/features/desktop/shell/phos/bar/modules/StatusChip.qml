import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    panelName: "settings"

    readonly property bool separateBattery: (Theme.rice.zones?.end ?? []).includes("battery") && !Settings.isBarModuleHidden("battery")
    readonly property bool showInlineBattery: !separateBattery && Power.hasBattery
    readonly property bool bluetoothOn: Bluetooth.defaultAdapter?.enabled ?? false
    readonly property bool bluetoothConnected: bluetoothOn && Bluetooth.devices.values.some(device => device.connected)
    readonly property real fixedPctWidth: Math.ceil(pctMetrics.advanceWidth)
    readonly property color fgColor: highlighted ? Theme.accentText : Theme.barText

    implicitWidth: row.implicitWidth + 18

    onWheel: wheel => {
        if (interactive)
            Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05);
    }

    TextMetrics {
        id: pctMetrics
        text: "100%"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Icon {
            name: Connectivity.icon
            size: 16
            color: root.fgColor
        }

        Icon {
            name: root.bluetoothConnected ? "bluetooth_connected" : "bluetooth"
            size: 16
            opacity: root.bluetoothOn ? 1 : 0.25
            color: root.fgColor
        }

        Icon {
            name: Audio.icon
            size: 17
            color: root.fgColor
        }

        RowLayout {
            visible: root.showInlineBattery
            spacing: 3

            Icon {
                name: Power.icon
                size: 17
                color: Power.percent < 15 && !Power.charging ? Theme.error : root.fgColor
            }

            Txt {
                Layout.preferredWidth: root.fixedPctWidth
                horizontalAlignment: Text.AlignRight
                text: `${Power.percent}%`
                font.pixelSize: Theme.fontSmall + 1
                color: root.fgColor
            }
        }
    }

    Rectangle {
        anchors { right: parent.right; top: parent.top; rightMargin: 5; topMargin: 4 }
        width: 6
        height: 6
        radius: 3
        color: Theme.warning
        opacity: Shell.keepAwake ? 1 : 0
    }
}
