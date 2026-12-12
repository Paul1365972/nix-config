pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import Quickshell.Services.Notifications
import qs.theme
import qs.services
import qs.components
import "../services/Weekdays.js" as Weekdays

Popout {
    id: root

    Subscription { onAdjust: delta => Weather.readers += delta }

    property date shown: new Date()
    readonly property var locale: Qt.locale()

    name: "calendar"
    cardWidth: 420

    RowLayout {
        width: parent.width
        spacing: 14

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Txt {
                Layout.fillWidth: true
                text: Shell.now.toLocaleDateString(root.locale, "dddd")
                color: Theme.accentInk
                font.weight: Font.DemiBold
            }

            Txt {
                Layout.fillWidth: true
                text: Shell.now.toLocaleDateString(root.locale, "d. MMMM yyyy")
                font.pixelSize: Theme.fontTitle + 2
                font.weight: Font.DemiBold
            }
        }

        RowLayout {
            visible: Weather.ready
            spacing: 8

            Icon { name: Weather.icon; size: 30; color: Theme.accentInk }

            ColumnLayout {
                spacing: 0

                Readout {
                    Layout.alignment: Qt.AlignLeft
                    text: `${Math.round(Weather.temperature)}°`
                    horizontalAlignment: Text.AlignLeft
                    color: Theme.text
                    font.pixelSize: Theme.fontTitle + 2
                    font.weight: Font.DemiBold
                }

                Txt {
                    Layout.maximumWidth: 120
                    text: Weather.condition
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                }
            }
        }
    }

    Box {
        width: parent.width
        height: month.implicitHeight + 20
        color: Theme.surfaceHigh
        radius: Theme.radius

        ColumnLayout {
            id: month
            anchors.fill: parent
            anchors.margins: 10
            spacing: 6

            RowLayout {
                Layout.fillWidth: true

                Txt {
                    Layout.fillWidth: true
                    Layout.leftMargin: 6
                    text: root.shown.toLocaleDateString(root.locale, "MMMM yyyy")
                    font.weight: Font.DemiBold
                }

                IconButton { icon: "chevron_left"; onClicked: root.shown = new Date(root.shown.getFullYear(), root.shown.getMonth() - 1, 1) }
                IconButton { icon: "chevron_right"; onClicked: root.shown = new Date(root.shown.getFullYear(), root.shown.getMonth() + 1, 1) }
            }

            Controls.DayOfWeekRow {
                Layout.fillWidth: true
                Layout.preferredHeight: 22
                locale: root.locale

                delegate: Txt {
                    required property int day
                    text: Weekdays.shortName(root.locale, day)
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall
                }
            }

            Controls.MonthGrid {
                id: days
                Layout.fillWidth: true
                Layout.preferredHeight: 192
                locale: root.locale
                month: root.shown.getMonth()
                year: root.shown.getFullYear()

                delegate: Item {
                    id: cell
                    required property int day
                    required property int month
                    required property bool today

                    Rectangle {
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        radius: Theme.radiusFull
                        visible: cell.today
                        color: Theme.accent
                    }

                    Txt {
                        anchors.centerIn: parent
                        text: cell.day
                        color: cell.today ? Theme.accentText : cell.month === days.month ? Theme.text : Theme.textFaint
                        font.weight: cell.today ? Font.DemiBold : Font.Normal
                    }
                }
            }
        }
    }

    RowLayout {
        width: parent.width

        Txt {
            Layout.fillWidth: true
            text: "Notifications"
            font.weight: Font.DemiBold
        }

        IconButton {
            icon: "speed"
            highlighted: Settings.notificationBurstMuting
            onClicked: Settings.notificationBurstMuting = !Settings.notificationBurstMuting
        }

        IconButton {
            icon: Settings.doNotDisturb ? "notifications_off" : "notifications_active"
            highlighted: Settings.doNotDisturb
            onClicked: Settings.doNotDisturb = !Settings.doNotDisturb
        }

        IconButton {
            icon: "clear_all"
            enabled: Notifications.count > 0
            opacity: enabled ? 1 : 0.35
            onClicked: Notifications.clearAll()
        }
    }

    MutedSenders { width: parent.width }

    ListView {
        id: list
        width: parent.width
        height: Math.min(contentHeight, 320)
        visible: Notifications.count > 0
        model: Notifications.historyModel
        spacing: 6
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        remove: Transition {
            NumberAnimation { property: "x"; to: list.width; duration: Theme.duration; easing.type: Easing.InCubic }
            NumberAnimation { property: "opacity"; to: 0; duration: Theme.duration; easing.type: Easing.InCubic }
        }

        displaced: Transition {
            NumberAnimation { property: "y"; duration: Theme.duration; easing.type: Easing.OutCubic }
            NumberAnimation { property: "x"; to: 0; duration: Theme.duration; easing.type: Easing.OutCubic }
            NumberAnimation { property: "opacity"; to: 1; duration: Theme.duration }
        }

        delegate: NotificationCard {
            required property Notification modelData
            width: list.width
            notification: modelData
            compact: true
        }
    }

    EmptyState {
        visible: Notifications.count === 0
        width: parent.width
        icon: "notifications_none"
        detail: "No notifications"
    }
}
