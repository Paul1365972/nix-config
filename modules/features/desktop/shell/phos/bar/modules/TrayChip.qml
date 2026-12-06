pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.theme
import qs.components

Item {
    id: root

    required property var barWindow
    property bool interactive: true
    property int maxIcons: 6
    property bool expanded: false

    readonly property var items: SystemTray.items.values
    readonly property int total: items.length
    readonly property int shownCount: expanded ? total : Math.min(total, maxIcons)
    readonly property bool hasOverflow: total > maxIcons

    visible: total > 0
    implicitWidth: visible ? row.implicitWidth + (Theme.rice.barShell === "pills" ? 12 : 0) : 0
    implicitHeight: Theme.rice.barShell === "pills" ? Theme.barHeight : 26

    Box {
        visible: Theme.rice.barShell === "pills" && root.visible
        anchors.fill: parent
        radius: Theme.radiusFull
        color: Theme.barSurface
        border.width: Theme.borderWidth
        border.color: Theme.barFrame

        Rectangle {
            visible: Theme.hardShadow > 0
            x: 0
            y: Theme.hardShadow
            width: parent.width
            height: parent.height
            radius: parent.radius
            color: Theme.shadowColor
            z: -1
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: root.shownCount

            Clickable {
                id: entry

                required property int index
                readonly property SystemTrayItem trayItem: root.items[index] ?? null

                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                width: 24
                height: 24
                enabled: root.interactive && trayItem !== null
                onClicked: mouse => {
                    if (!trayItem)
                        return;
                    if (mouse.button === Qt.LeftButton && !trayItem.onlyMenu) {
                        trayItem.activate();
                    } else if (trayItem.hasMenu && root.barWindow) {
                        const pos = root.barWindow.contentItem.mapFromItem(entry, 0, Theme.barBottom ? -6 : entry.height + 6);
                        trayItem.display(root.barWindow, pos.x, pos.y);
                    }
                }
                onWheel: wheel => trayItem?.scroll(wheel.angleDelta.y, false)

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 16
                    source: entry.trayItem?.icon ?? ""
                    asynchronous: true
                }
            }
        }

        IconButton {
            visible: root.hasOverflow
            implicitWidth: 22
            implicitHeight: 24
            icon: root.expanded ? "chevron_right" : "more_horiz"
            iconSize: 15
            iconColor: Theme.barMuted
            enabled: root.interactive
            onClicked: root.expanded = !root.expanded
        }
    }
}
