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
    readonly property var connectedBluetooth: Bluetooth.defaultAdapter?.devices.values.filter(device => device.connected) ?? []

    function open(next: string): void {
        travel = 1;
        page = next;
    }

    function back(): void {
        travel = -1;
        page = current?.parent ?? "main";
    }

    name: "settings"
    cardWidth: 404

    nested: page !== "main"
    onBackRequested: back()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Left && event.modifiers & Qt.AltModifier && page !== "main") {
            back();
            event.accepted = true;
        }
    }

    RowLayout {
        width: parent.width
        id: heading
        visible: root.page !== "main"

        IconButton { keyboard: true; Accessible.name: "Back"; icon: "arrow_back"; onClicked: root.back() }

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

    PageViewport {
        width: parent.width
        height: implicitHeight
        limit: root.contentLimit - (heading.visible ? heading.height + root.contentSpacing : 0)
        direction: root.travel
        page: root.current?.body ?? home
    }

    Component {
        id: home

        ColumnLayout {
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                Clickable {
                    id: batteryLink
                    keyboard: true
                    Accessible.name: "Battery and power"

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
                                font.family: Theme.displayFamily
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
                            visible: Power.hasBattery
                            text: Power.statusText
                            color: Theme.textMuted
                            font.pixelSize: Theme.fontSmall + 1
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                IconButton { keyboard: true; Accessible.name: "Appearance"; icon: "palette"; onClicked: Shell.openEdit(root.screen, "style") }
                IconButton {
                    keyboard: true
                    Accessible.name: "Lock"
                    icon: "lock"
                    onClicked: {
                        Shell.close();
                        Session.lock();
                    }
                }
                IconButton { keyboard: true; Accessible.name: "Power menu"; icon: "power_settings_new"; onClicked: Shell.toggle("session", root.screen) }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 6
                rowSpacing: 8

                LevelSlider {
                    Layout.fillWidth: true
                    label: "Volume"
                    enabled: Audio.sink !== null
                    icon: Audio.icon
                    value: Audio.volume
                    muted: Audio.muted
                    onMoved: value => Audio.setVolume(value)
                    onIconClicked: Audio.toggleMute()
                }

                IconButton { keyboard: true; Accessible.name: "Sound settings"; icon: "tune"; onClicked: root.open("sound") }

                LevelSlider {
                    Layout.fillWidth: true
                    Layout.columnSpan: 2
                    label: "Brightness"
                    canMute: false
                    visible: Brightness.available
                    icon: "brightness_6"
                    value: Brightness.value
                    onMoved: value => Brightness.set(value)
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ToggleTile {
                    icon: Connectivity.icon
                    label: "Wi-Fi"
                    detail: !Connectivity.enabled ? "Off" : Connectivity.active?.name ?? "Not connected"
                    active: Connectivity.enabled
                    expandable: true
                    onClicked: Connectivity.toggle()
                    onExpand: root.open("wifi")
                }

                ToggleTile {
                    icon: root.connectedBluetooth.length > 0 ? "bluetooth_connected" : "bluetooth"
                    label: "Bluetooth"
                    detail: !Bluetooth.defaultAdapter ? "Unavailable" : !Bluetooth.defaultAdapter.enabled ? "Off"
                        : root.connectedBluetooth.length === 1 ? root.connectedBluetooth[0].name
                        : root.connectedBluetooth.length > 1 ? `${root.connectedBluetooth.length} devices`
                        : "On"
                    active: Bluetooth.defaultAdapter?.enabled ?? false
                    expandable: Boolean(Bluetooth.defaultAdapter)
                    enabled: Boolean(Bluetooth.defaultAdapter)
                    onClicked: { if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled; }
                    onExpand: root.open("bluetooth")
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 12
                rowSpacing: 4

                Switch {
                    icon: Power.currentMode.icon
                    label: Power.currentMode.label
                    cycles: true
                    active: Power.powerMode !== "balanced"
                    onClicked: Power.cyclePowerMode()
                }

                Switch {
                    icon: "nightlight"
                    label: Settings.nightLight === "auto" ? "Night · auto" : "Night light"
                    cycles: true
                    active: Shell.nightLight
                    onClicked: Shell.cycleNightLight()
                }

                Switch {
                    icon: Settings.doNotDisturb ? "notifications_off" : "notifications"
                    label: "Do not disturb"
                    active: Settings.doNotDisturb
                    onClicked: Settings.doNotDisturb = !Settings.doNotDisturb
                }

                Switch {
                    icon: "coffee"
                    label: "Keep awake"
                    active: Shell.keepAwake
                    onClicked: Shell.keepAwake = !Shell.keepAwake
                }
            }
        }
    }

    component Switch: Clickable {
        id: control

        required property string icon
        required property string label
        required property bool active
        property bool cycles: false

        Layout.fillWidth: true
        implicitHeight: 40
        keyboard: true
        radius: Theme.radiusSmall
        Accessible.name: label + (active ? " on" : " off")

        RowLayout {
            anchors { fill: parent; leftMargin: 8; rightMargin: 6 }
            spacing: Theme.precise ? 5 : 8

            Icon {
                size: 18
                name: control.icon
                filled: control.active
                color: control.active ? Theme.accentInk : Theme.textMuted
            }

            Txt {
                Layout.fillWidth: true
                text: control.label
                font.pixelSize: Theme.precise ? Theme.fontSmall : Theme.fontBody - 1
            }

            Icon {
                visible: control.cycles
                name: "sync"
                size: 15
                color: Theme.textFaint
            }

            Rectangle {
                visible: !control.cycles
                implicitWidth: 27
                implicitHeight: 15
                radius: Theme.radiusFull
                color: control.active ? Theme.accentInk : Qt.alpha(Theme.text, 0.19)

                Rectangle {
                    x: control.active ? 14 : 2
                    y: 2
                    width: 11
                    height: 11
                    radius: Theme.radiusFull
                    color: control.active ? Theme.background : Theme.text
                    Behavior on x { NumberAnimation { duration: Theme.durationFast; easing.type: Theme.enterCurve } }
                }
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
        BatteryOverview {}
    }

    Component {
        id: equalizerPage
        EqualizerControls {}
    }
}
