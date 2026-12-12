pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Column {
    id: root

    visible: Notifications.mutedSenders.length > 0
    spacing: 6

    Repeater {
        model: Notifications.mutedSenders

        Box {
            id: entry

            required property var modelData

            width: root.width
            height: 44
            color: Theme.surfaceHigh

            RowLayout {
                anchors { fill: parent; leftMargin: 12; rightMargin: 8 }
                spacing: 10

                Icon {
                    name: "notifications_paused"
                    size: 20
                    color: Theme.warning
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Txt {
                        Layout.fillWidth: true
                        text: `${entry.modelData.sender} is muted`
                        font.weight: Font.DemiBold
                    }

                    Txt {
                        Layout.fillWidth: true
                        text: `${entry.modelData.heldBack} held back · ${entry.modelData.minutesLeft} min left`
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSmall
                    }
                }

                Chip {
                    implicitHeight: 30
                    restColor: Theme.surface
                    icon: "notifications_active"
                    keyboard: true
                    Accessible.name: "Unmute " + entry.modelData.sender
                    label: "Unmute"
                    onClicked: Notifications.unmute(entry.modelData.sender)
                }
            }
        }
    }
}
