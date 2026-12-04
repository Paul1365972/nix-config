pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    property string page: "main"

    name: "settings"
    cardWidth: 400
    onOpenChanged: {
        if (!open)
            page = "main";
    }

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property var profiles: [
        { profile: PowerProfile.PowerSaver, label: "Saver", icon: "eco" },
        { profile: PowerProfile.Balanced, label: "Balanced", icon: "balance" },
        { profile: PowerProfile.Performance, label: "Performance", icon: "bolt" }
    ]
    readonly property var currentProfile: profiles.find(entry => entry.profile === PowerProfiles.profile) ?? profiles[1]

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

        IconButton {
            icon: "palette"
            onClicked: Panels.toggleOverlay("style")
        }

        IconButton {
            icon: "lock"
            onClicked: Session.run("lock")
        }

        IconButton {
            icon: "power_settings_new"
            onClicked: Panels.toggleOverlay("session")
        }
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

            IconButton {
                icon: "tune"
                onClicked: root.page = "audio"
            }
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
            readonly property var connected: Bluetooth.devices.values.filter(device => device.connected)
            icon: connected.length > 0 ? "bluetooth_connected" : "bluetooth"
            label: "Bluetooth"
            detail: !(Bluetooth.defaultAdapter?.enabled ?? false) ? "Off" : connected.length === 1 ? connected[0].name : connected.length > 1 ? `${connected.length} devices` : "On"
            active: Bluetooth.defaultAdapter?.enabled ?? false
            expandable: true
            onClicked: {
                if (Bluetooth.defaultAdapter)
                    Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
            }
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
            detail: NightLight.label
            active: NightLight.active
            onClicked: NightLight.cycle()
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
            detail: Panels.caffeine ? "On" : "Off"
            active: Panels.caffeine
            onClicked: Panels.caffeine = !Panels.caffeine
        }
    }

    RowLayout {
        width: parent.width
        visible: root.page === "main"
        spacing: 0

        Repeater {
            model: Theme.schemes

            Item {
                id: swatch

                required property Scheme modelData
                readonly property bool current: modelData.key === Theme.scheme.key

                Layout.fillWidth: true
                implicitHeight: 40

                Rectangle {
                    anchors.centerIn: parent
                    width: 34
                    height: 34
                    radius: 17
                    color: swatch.modelData.background
                    border.width: swatch.current ? 2 : 1
                    border.color: swatch.current ? Theme.text : Theme.outline

                    Rectangle {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        radius: 8
                        color: swatch.modelData.accent
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Settings.theme = swatch.modelData.key
                }
            }
        }
    }

    Header {
        visible: root.page === "wifi"
        title: "Wi-Fi"
    }

    WifiList {
        visible: root.page === "wifi"
        width: parent.width
        scanning: root.open && root.page === "wifi"
    }

    Header {
        visible: root.page === "bluetooth"
        title: "Bluetooth"
    }

    BluetoothList {
        visible: root.page === "bluetooth"
        width: parent.width
        discovering: root.open && root.page === "bluetooth"
    }

    Header {
        visible: root.page === "audio"
        title: "Sound"
    }

    AudioMixer {
        visible: root.page === "audio"
        width: parent.width
    }

    component Header: RowLayout {
        property string title

        width: parent.width

        IconButton {
            icon: "arrow_back"
            onClicked: root.page = "main"
        }

        Txt {
            Layout.fillWidth: true
            text: parent.title
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
        }
    }
}
