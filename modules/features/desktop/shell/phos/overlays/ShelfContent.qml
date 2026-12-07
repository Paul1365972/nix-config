pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    required property ShelfTray tray

    property var selected: []

    readonly property var chosen: selected.length > 0 ? selected.filter(path => Shelf.paths.includes(path)) : Shelf.paths
    readonly property var devices: Tailscale.devices.filter(device => device.receivesFiles && device.online)
    readonly property int tileWidth: 76
    readonly property int tileHeight: 90
    readonly property int rows: Math.ceil(Shelf.count / 3)
    readonly property real visibleRows: Math.min(rows, 3.4)

    function toggle(path: string): void {
        selected = selected.includes(path) ? selected.filter(candidate => candidate !== path) : selected.concat([path]);
    }

    function deviceAt(from: Item, x: real, y: real): var {
        const spot = from.mapToItem(targets, x, y);
        return targets.childAt(spot.x, spot.y)?.device ?? null;
    }

    spacing: Theme.spacing + 2

    Component.onCompleted: Tailscale.readers++
    Component.onDestruction: Tailscale.readers--

    RowLayout {
        Layout.fillWidth: true
        spacing: 2

        Icon {
            name: "shelves"
            size: 18
            color: Theme.accentInk
        }

        Txt {
            Layout.fillWidth: true
            Layout.leftMargin: 6
            text: Shelf.count === 0 ? "Shelf" : `Shelf · ${Shelf.count}`
            font.weight: Font.ExtraBold
        }

        Repeater {
            model: [
                { icon: "content_copy", shown: Shelf.count > 0, lit: false, run: () => Shelf.copy(root.chosen) },
                { icon: "delete_sweep", shown: Shelf.count > 0, lit: false, run: () => Shelf.clear() },
                { icon: "push_pin", shown: true, lit: Shelf.open, run: () => Shelf.open = !Shelf.open },
                { icon: "close", shown: true, lit: false, run: () => root.tray.dismiss() }
            ]

            IconButton {
                required property var modelData

                visible: modelData.shown
                implicitWidth: 28
                implicitHeight: 28
                icon: modelData.icon
                iconSize: 16
                filled: modelData.lit
                iconColor: modelData.lit ? Theme.accentInk : Theme.textMuted
                onClicked: modelData.run()
            }
        }
    }

    Box {
        visible: Shelf.count === 0
        Layout.fillWidth: true
        implicitHeight: 96
        color: Theme.surfaceHigh
        border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
        border.color: Theme.frame

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 4

            Icon {
                Layout.alignment: Qt.AlignHCenter
                name: "place_item"
                size: 30
                color: Theme.textFaint
            }

            Txt {
                text: "Drop files here to park them"
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                font.weight: Font.DemiBold
            }
        }
    }

    Flickable {
        visible: Shelf.count > 0
        Layout.fillWidth: true
        implicitHeight: root.visibleRows * (root.tileHeight + grid.spacing) - grid.spacing
        contentHeight: grid.implicitHeight
        clip: true
        interactive: root.rows > root.visibleRows
        boundsBehavior: Flickable.StopAtBounds

        Flow {
            id: grid
            width: parent.width
            spacing: 8

            Repeater {
                model: Shelf.items

                ShelfTile {
                    width: root.tileWidth
                    height: root.tileHeight
                    content: root
                }
            }
        }
    }

    SectionTag {
        visible: Tailscale.connected
        Layout.fillWidth: true
        text: "Send to"
        detail: Tailscale.taildropNotice || (root.selected.length > 0 ? `${root.chosen.length} selected` : "")
    }

    Flow {
        id: targets
        visible: Tailscale.connected && root.devices.length > 0
        Layout.fillWidth: true
        spacing: 6

        Repeater {
            model: root.devices

            Chip {
                required property var modelData
                readonly property var device: modelData

                icon: modelData.icon
                label: modelData.name
                highlighted: root.tray.aimed?.id === modelData.id
                enabled: Shelf.count > 0 || highlighted
                onClicked: Shelf.send(modelData, root.chosen)
            }
        }
    }

    Txt {
        visible: Tailscale.connected && root.devices.length === 0
        Layout.fillWidth: true
        text: "No device is online to receive files."
        color: Theme.textFaint
        font.pixelSize: Theme.fontSmall
    }
}
