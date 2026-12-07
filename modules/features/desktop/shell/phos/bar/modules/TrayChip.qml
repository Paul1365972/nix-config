pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    property bool expanded: false

    readonly property SystemTrayItem replaced: Look.hasModule("inputMode") ? InputMode.indicator : null
    readonly property var items: SystemTray.items.values.filter(item => item !== replaced)
    readonly property int total: items.length
    readonly property int shownCount: expanded ? total : Math.min(total, options.limit)
    readonly property bool hasOverflow: total > options.limit

    shown: total > 0
    clickable: false
    implicitWidth: row.implicitWidth + (pillFrame ? 12 : 0)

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
                    } else if (trayItem.hasMenu) {
                        const pos = root.slot.barWindow.contentItem.mapFromItem(entry, 0, Theme.barBottom ? -6 : entry.height + 6);
                        trayItem.display(root.slot.barWindow, pos.x, pos.y);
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
