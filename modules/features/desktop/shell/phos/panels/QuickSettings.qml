pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    property string page: "main"

    name: "settings"
    cardWidth: 400

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property var profiles: [
        { profile: PowerProfile.PowerSaver, label: "Saver", icon: "eco" },
        { profile: PowerProfile.Balanced, label: "Balanced", icon: "balance" },
        { profile: PowerProfile.Performance, label: "Performance", icon: "bolt" }
    ]
    readonly property var currentProfile: profiles.find(entry => entry.profile === PowerProfiles.profile) ?? profiles[1]
    readonly property var connectedBluetooth: Bluetooth.devices.values.filter(device => device.connected)

    function remaining(): string {
        if (!battery?.isLaptopBattery)
            return "";
        const seconds = battery.state === UPowerDeviceState.Charging ? battery.timeToFull : battery.timeToEmpty;
        if (seconds <= 0)
            return battery.state === UPowerDeviceState.FullyCharged ? "Full" : "";
        const hours = Math.floor(seconds / 3600);
        const minutes = Math.round((seconds % 3600) / 60);
        const span = hours > 0 ? `${hours} h ${minutes} min` : `${minutes} min`;
        return battery.state === UPowerDeviceState.Charging ? `${span} until full` : `${span} left`;
    }

    RowLayout {
        width: parent.width
        visible: root.page === "main"

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Txt {
                text: root.battery?.isLaptopBattery ? `${Math.round(root.battery.percentage * 100)}%` : "Plugged in"
                font.pixelSize: Theme.fontHeadline
                font.weight: Font.DemiBold
            }

            Txt {
                text: root.remaining()
                visible: text !== ""
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall + 1
            }
        }

        IconButton { icon: "palette"; onClicked: Shell.openEdit(root.screen, "style") }
        IconButton {
            icon: "lock"
            onClicked: {
                Shell.active = "";
                Quickshell.execDetached(["loginctl", "lock-session"]);
            }
        }
        IconButton { icon: "power_settings_new"; onClicked: Shell.toggle("session", root.screen) }
    }

    ColumnLayout {
        width: parent.width
        spacing: 8
        visible: root.page === "main"

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            LevelSlider {
                Layout.fillWidth: true
                icon: Audio.icon
                value: Audio.volume
                muted: Audio.muted
                onMoved: value => Audio.setVolume(value)
                onIconClicked: Audio.toggleMute()
            }

            IconButton { icon: "tune"; onClicked: root.page = "audio" }
        }

        LevelSlider {
            Layout.fillWidth: true
            Layout.rightMargin: 40
            visible: Brightness.available
            icon: "brightness_6"
            value: Brightness.value
            onMoved: value => Brightness.set(value)
        }
    }

    GridLayout {
        width: parent.width
        visible: root.page === "main"
        columns: 2
        columnSpacing: 8
        rowSpacing: 8

        Tile {
            Layout.fillWidth: true
            icon: Connectivity.icon
            label: Connectivity.wired ? "Ethernet" : "Wi-Fi"
            detail: Connectivity.wired ? "Connected" : Connectivity.label
            active: Connectivity.enabled
            expandable: true
            onClicked: Connectivity.toggle()
            onExpand: root.page = "wifi"
        }

        Tile {
            Layout.fillWidth: true
            icon: root.connectedBluetooth.length > 0 ? "bluetooth_connected" : "bluetooth"
            label: "Bluetooth"
            detail: !(Bluetooth.defaultAdapter?.enabled ?? false) ? "Off"
                : root.connectedBluetooth.length === 1 ? root.connectedBluetooth[0].name
                : root.connectedBluetooth.length > 1 ? `${root.connectedBluetooth.length} devices`
                : "On"
            active: Bluetooth.defaultAdapter?.enabled ?? false
            expandable: true
            onClicked: { if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled; }
            onExpand: root.page = "bluetooth"
        }

        Tile {
            Layout.fillWidth: true
            icon: root.currentProfile.icon
            label: "Power mode"
            detail: root.currentProfile.label
            active: PowerProfiles.profile !== PowerProfile.Balanced
            onClicked: {
                const index = root.profiles.indexOf(root.currentProfile);
                let next = root.profiles[(index + 1) % root.profiles.length];
                if (next.profile === PowerProfile.Performance && !PowerProfiles.hasPerformanceProfile)
                    next = root.profiles[0];
                PowerProfiles.profile = next.profile;
            }
        }

        Tile {
            Layout.fillWidth: true
            icon: "nightlight"
            label: "Night light"
            detail: Shell.nightLightLabel
            active: Shell.nightLight
            onClicked: Shell.cycleNightLight()
        }

        Tile {
            Layout.fillWidth: true
            icon: Settings.doNotDisturb ? "notifications_off" : "notifications"
            label: "Do not disturb"
            detail: Settings.doNotDisturb ? "On" : "Off"
            active: Settings.doNotDisturb
            onClicked: Settings.doNotDisturb = !Settings.doNotDisturb
        }

        Tile {
            Layout.fillWidth: true
            icon: "coffee"
            label: "Keep awake"
            detail: Shell.keepAwake ? "On" : "Off"
            active: Shell.keepAwake
            onClicked: Shell.keepAwake = !Shell.keepAwake
        }
    }

    RowLayout {
        width: parent.width
        visible: root.page !== "main"

        IconButton { icon: "arrow_back"; onClicked: root.page = "main" }

        Txt {
            Layout.fillWidth: true
            text: root.page === "wifi" ? "Wi-Fi" : root.page === "bluetooth" ? "Bluetooth" : "Sound"
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
        }
    }

    Loader {
        width: parent.width
        visible: source !== ""
        source: ({ wifi: "WifiList.qml", bluetooth: "BluetoothList.qml", audio: "AudioMixer.qml" })[root.page] ?? ""
    }

    component Tile: Clickable {
        id: tile

        property string icon
        property string label
        property string detail
        property bool active: false
        property bool expandable: false

        signal expand

        radius: Theme.morphPill && active ? 999 : Theme.radius
        highlighted: active
        restColor: Theme.surfaceHigh
        tactileShadow: Theme.hardShadow > 0
        showBorder: Theme.borderWidth > 1
        implicitHeight: 60

        RowLayout {
            anchors { fill: parent; leftMargin: 14; rightMargin: tile.expandable ? 4 : 14 }
            spacing: 12

            Icon {
                name: tile.icon
                filled: tile.active
                size: 22
                color: tile.active ? Theme.accentText : Theme.text
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Txt {
                    Layout.fillWidth: true
                    text: tile.label
                    font.weight: Font.Medium
                    color: tile.active ? Theme.accentText : Theme.text
                }

                Txt {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: tile.detail
                    font.pixelSize: Theme.fontSmall
                    color: tile.active ? Qt.alpha(Theme.accentText, 0.78) : Theme.textMuted
                }
            }

            IconButton {
                visible: tile.expandable
                icon: "chevron_right"
                iconColor: tile.active ? Theme.accentText : Theme.textMuted
                onClicked: tile.expand()
            }
        }
    }
}
