pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import Quickshell
import Quickshell.Services.Notifications
import qs.components
import qs.services
import qs.theme

ListView {
    id: list

    property var expanded: []
    readonly property var groups: {
        const bySender = new Map();
        for (const notification of Notifications.history) {
            const name = Notifications.sender(notification);
            if (!bySender.has(name))
                bySender.set(name, []);
            bySender.get(name).push(notification);
        }
        return bySender;
    }

    function toggle(name: string): void {
        expanded = expanded.includes(name) ? expanded.filter(item => item !== name) : expanded.concat(name);
    }

    visible: count > 0
    clip: true
    spacing: 5
    boundsBehavior: Flickable.StopAtBounds
    Controls.ScrollBar.vertical: Controls.ScrollBar {}
    model: ScriptModel {
        values: {
            const rows = [];
            for (const [name, items] of list.groups) {
                if (list.expanded.includes(name))
                    rows.push(...items);
                else
                    rows.push(items[0]);
            }
            return rows;
        }
    }

    add: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durationFast }
    }
    displaced: Transition {
        NumberAnimation { property: "y"; duration: Theme.duration; easing.type: Theme.enterCurve }
    }

    delegate: Column {
        id: row

        required property Notification modelData
        readonly property string sender: modelData ? Notifications.sender(modelData) : ""
        readonly property var items: list.groups.get(sender) ?? []
        readonly property bool expanded: list.expanded.includes(sender)

        width: list.width - (list.contentHeight > list.height ? 10 : 0)
        spacing: 3

        RowLayout {
            visible: row.items[0] === row.modelData
            width: parent.width
            spacing: 4

            Clickable {
                Layout.fillWidth: true
                implicitHeight: 32
                keyboard: true
                enabled: row.items.length > 1
                Accessible.name: (row.expanded ? "Collapse " : "Expand ") + row.sender
                radius: Theme.radiusSmall
                onClicked: list.toggle(row.sender)

                RowLayout {
                    anchors { fill: parent; leftMargin: 5; rightMargin: 6 }
                    spacing: 7

                    AppIcon {
                        size: 18
                        icon: row.modelData?.appIcon ?? ""
                        application: row.modelData?.desktopEntry ?? ""
                        fallback: "notifications"
                        fallbackColor: Theme.accentInk
                    }

                    Txt {
                        Layout.maximumWidth: row.width - 130
                        text: row.sender
                        font.weight: Font.DemiBold
                        font.pixelSize: Theme.fontSmall + 1
                    }

                    Txt {
                        visible: row.items.length > 1
                        text: row.items.length
                        color: Theme.accentInk
                        font.weight: Font.Bold
                        font.pixelSize: Theme.fontSmall
                    }

                    Icon {
                        visible: row.items.length > 1
                        name: row.expanded ? "expand_less" : "expand_more"
                        size: 17
                        color: Theme.textMuted
                    }

                    Item { Layout.fillWidth: true }
                }
            }

            IconButton {
                visible: row.items.length > 1
                keyboard: true
                Accessible.name: "Clear notifications from " + row.sender
                icon: "clear_all"
                iconSize: 18
                implicitHeight: 30
                onClicked: {
                    for (const item of row.items.slice())
                        item.dismiss();
                }
            }
        }

        NotificationCard {
            width: parent.width
            notification: row.modelData
            compact: true
        }
    }
}
