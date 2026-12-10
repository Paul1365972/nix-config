pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Wayland

PanelWindow {
    id: root

    readonly property int columns: 4
    readonly property var apps: [
        { icon: "public", label: "Browser", unit: "chromium", appId: "chromium-browser" },
        { icon: "movie", label: "Videos", unit: "videos", appId: "mpv" },
        { icon: "folder", label: "Dateien", unit: "files", appId: "thunar" },
        { icon: "sports_esports", label: "GameCube", unit: "gamecube", appId: "gamecube" },
        { icon: "computer", label: "Pauls PC", unit: "moonlight-stream", appId: "com.moonlight_stream.Moonlight" },
        { icon: "bluetooth", label: "Bluetooth", view: "bluetooth" },
        { icon: "power_settings_new", label: "Ausschalten", view: "power" }
    ]
    readonly property var power: [
        { icon: "arrow_back", label: "Abbrechen", view: "apps" },
        { icon: "restart_alt", label: "Neu starten", command: ["systemctl", "reboot"] },
        { icon: "power_settings_new", label: "Ausschalten", command: ["systemctl", "poweroff"] }
    ]
    readonly property var back: ({ icon: "arrow_back", label: "Zurück", view: "apps" })
    readonly property var devices: Bluetooth.devices.values
        .filter(device => device.paired || device.deviceName !== "")
        .sort((left, right) => (right.connected - left.connected) || (right.paired - left.paired) || left.name.localeCompare(right.name))
        .slice(0, 2 * columns - 1)
    readonly property var views: ({
        apps: { heading: "", entries: apps },
        bluetooth: { heading: "Gerät in den Kopplungsmodus bringen, dann hier auswählen", entries: [back, ...devices] },
        power: { heading: "darkness ausschalten?", entries: power }
    })

    function connect(device: BluetoothDevice): void {
        if (device.connected)
            device.disconnect();
        else if (device.paired)
            device.connect();
        else
            device.pair();
    }

    anchors { top: true; bottom: true; left: true; right: true }
    color: Theme.wall
    WlrLayershell.namespace: "darkness-home"
    WlrLayershell.layer: Desk.homeActive ? WlrLayer.Overlay : WlrLayer.Background
    WlrLayershell.keyboardFocus: Desk.homeActive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Binding {
        target: Bluetooth.defaultAdapter
        property: "discovering"
        value: true
        when: Desk.homeActive && Desk.view === "bluetooth" && (Bluetooth.defaultAdapter?.enabled ?? false)
    }

    Image {
        anchors.fill: parent
        source: "wallpaper.png"
        sourceSize.width: width
        fillMode: Image.PreserveAspectCrop
        horizontalAlignment: Image.AlignLeft
        verticalAlignment: Image.AlignBottom
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Desk.back()
    }

    Column {
        anchors { top: parent.top; right: parent.right; topMargin: 40; rightMargin: 48 }
        width: grid.columns * 176 + (grid.columns - 1) * grid.spacing
        spacing: 16
        Keys.onEscapePressed: Desk.back()

        Label {
            height: 32
            text: root.views[Desk.view].heading
            font.pixelSize: 24
        }

        Grid {
            id: grid

            columns: root.columns
            spacing: 16

            Repeater {
                id: tiles

                model: ScriptModel {
                    values: root.views[Desk.view].entries
                }
                onItemAdded: (index, item) => {
                    if (index === 0)
                        item.forceActiveFocus();
                }

                Tile {
                    id: tile

                    required property var modelData
                    required property int index
                    readonly property BluetoothDevice device: modelData as BluetoothDevice

                    function focusTile(offset: int): void {
                        tiles.itemAt(index + offset)?.forceActiveFocus();
                    }

                    icon: device ? (device.connected ? "bluetooth_connected" : "bluetooth") : modelData.icon
                    label: device ? device.name : modelData.label
                    detail: {
                        if (!device)
                            return "";
                        if (device.pairing || device.state === BluetoothDeviceState.Connecting)
                            return "Verbindet …";
                        if (device.connected)
                            return "Verbunden";
                        return device.paired ? "Verbinden" : "Koppeln";
                    }
                    onTriggered: device ? root.connect(device) : Desk.run(modelData)
                    Keys.onLeftPressed: focusTile(-1)
                    Keys.onRightPressed: focusTile(1)
                    Keys.onUpPressed: focusTile(-root.columns)
                    Keys.onDownPressed: focusTile(root.columns)
                }
            }
        }
    }
}
