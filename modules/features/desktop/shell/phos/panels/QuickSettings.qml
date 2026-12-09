pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    property string page: "main"
    property int travel: 1

    readonly property var pages: ({
        wifi: { title: "Wi-Fi", parent: "main", body: wifiPage },
        bluetooth: { title: "Bluetooth", parent: "main", body: bluetoothPage },
        sound: { title: "Sound", parent: "main", body: soundPage },
        battery: { title: "Battery", parent: "main", body: batteryPage },
        equalizer: { title: "Equalizer", detail: Equalizer.outputLabel || "No output", parent: "sound", body: equalizerPage }
    })
    readonly property var current: pages[page] ?? null
    readonly property var connectedBluetooth: Bluetooth.devices.values.filter(device => device.connected)

    function open(next: string): void {
        travel = 1;
        page = next;
    }

    function back(): void {
        travel = -1;
        page = current?.parent ?? "main";
    }

    name: "settings"
    cardWidth: 400

    onPageChanged: entrance.restart()
    Component.onCompleted: {
        Hardware.watchers++;
        Firmware.watchers++;
    }
    Component.onDestruction: {
        Hardware.watchers--;
        Firmware.watchers--;
    }

    ColumnLayout {
        id: stage

        width: parent.width
        transform: Translate { id: slide }

        ParallelAnimation {
            id: entrance

            NumberAnimation { target: slide; property: "x"; from: root.travel * 16; to: 0; duration: Theme.duration; easing.type: Easing.OutCubic }
            NumberAnimation { target: stage; property: "opacity"; from: 0; to: 1; duration: Theme.duration; easing.type: Easing.OutCubic }
        }

        ColumnLayout {
            visible: root.page === "main"
            Layout.fillWidth: true
            spacing: Theme.spacing + 4

            RowLayout {
                Layout.fillWidth: true

                Clickable {
                    id: batteryLink

                    Layout.fillWidth: true
                    Layout.maximumWidth: implicitWidth
                    Layout.leftMargin: -8
                    Layout.topMargin: -3
                    Layout.bottomMargin: -3
                    implicitWidth: headline.implicitWidth + 16
                    implicitHeight: headline.implicitHeight + 6
                    radius: Theme.radiusSmall
                    onClicked: root.open("battery")

                    ColumnLayout {
                        id: headline

                        anchors { left: parent.left; right: parent.right; leftMargin: 8; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        spacing: 0

                        RowLayout {
                            spacing: 2

                            Txt {
                                text: Power.hasBattery ? `${Power.percent}%` : "Plugged in"
                                font.pixelSize: Theme.fontHeadline
                                font.weight: Font.DemiBold
                            }

                            Icon {
                                Layout.topMargin: 2
                                name: "chevron_right"
                                size: 22
                                color: batteryLink.containsMouse ? Theme.text : Theme.textFaint
                            }
                        }

                        Txt {
                            Layout.fillWidth: true
                            text: Power.hasBattery ? Power.statusText : "No battery"
                            color: Theme.textMuted
                            font.pixelSize: Theme.fontSmall + 1
                        }
                    }
                }

                Item { Layout.fillWidth: true }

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

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 6
                rowSpacing: 8

                LevelSlider {
                    Layout.fillWidth: true
                    icon: Audio.icon
                    value: Audio.volume
                    muted: Audio.muted
                    onMoved: value => Audio.setVolume(value)
                    onIconClicked: Audio.toggleMute()
                }

                IconButton { icon: "tune"; onClicked: root.open("sound") }

                LevelSlider {
                    Layout.fillWidth: true
                    visible: Brightness.available
                    icon: "brightness_6"
                    value: Brightness.value
                    onMoved: value => Brightness.set(value)
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 8
                rowSpacing: 8

                ToggleTile {
                    icon: Connectivity.icon
                    label: Connectivity.wired ? "Ethernet" : "Wi-Fi"
                    detail: Connectivity.wired ? "Connected" : Connectivity.label
                    active: Connectivity.enabled
                    expandable: true
                    onClicked: Connectivity.toggle()
                    onExpand: root.open("wifi")
                }

                ToggleTile {
                    icon: root.connectedBluetooth.length > 0 ? "bluetooth_connected" : "bluetooth"
                    label: "Bluetooth"
                    detail: !(Bluetooth.defaultAdapter?.enabled ?? false) ? "Off"
                        : root.connectedBluetooth.length === 1 ? root.connectedBluetooth[0].name
                        : root.connectedBluetooth.length > 1 ? `${root.connectedBluetooth.length} devices`
                        : "On"
                    active: Bluetooth.defaultAdapter?.enabled ?? false
                    expandable: true
                    onClicked: { if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled; }
                    onExpand: root.open("bluetooth")
                }

                ToggleTile {
                    icon: Power.currentMode.icon
                    label: "Power mode"
                    detail: Power.currentMode.label
                    active: Power.powerMode !== "balanced"
                    onClicked: Power.cyclePowerMode()
                }

                ToggleTile {
                    icon: "nightlight"
                    label: "Night light"
                    detail: Shell.nightLightLabel
                    active: Shell.nightLight
                    onClicked: Shell.cycleNightLight()
                }

                ToggleTile {
                    icon: Settings.doNotDisturb ? "notifications_off" : "notifications"
                    label: "Do not disturb"
                    detail: Settings.doNotDisturb ? "On" : "Off"
                    active: Settings.doNotDisturb
                    onClicked: Settings.doNotDisturb = !Settings.doNotDisturb
                }

                ToggleTile {
                    icon: "coffee"
                    label: "Keep awake"
                    detail: Shell.keepAwake ? "On" : "Off"
                    active: Shell.keepAwake
                    onClicked: Shell.keepAwake = !Shell.keepAwake
                }
            }
        }

        ColumnLayout {
            visible: root.page !== "main"
            Layout.fillWidth: true
            spacing: Theme.spacing + 4

            RowLayout {
                Layout.fillWidth: true

                IconButton { icon: "arrow_back"; onClicked: root.back() }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: -1

                    Txt {
                        Layout.fillWidth: true
                        text: root.current?.title ?? ""
                        font.pixelSize: Theme.fontTitle
                        font.weight: Font.DemiBold
                    }

                    Txt {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: root.current?.detail ?? ""
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSmall
                    }
                }

                EqualizerSwitch { visible: root.page === "equalizer" }
            }

            Loader {
                Layout.fillWidth: true
                sourceComponent: root.current?.body ?? null
            }
        }
    }

    Component {
        id: wifiPage
        WifiList {}
    }

    Component {
        id: bluetoothPage
        BluetoothList {}
    }

    Component {
        id: soundPage
        AudioMixer { onEqualizerRequested: root.open("equalizer") }
    }

    Component {
        id: batteryPage
        BatteryOverview { titled: false }
    }

    Component {
        id: equalizerPage
        EqualizerControls {}
    }
}
