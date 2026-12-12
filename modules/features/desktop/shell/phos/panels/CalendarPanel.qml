pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "../services/Weekdays.js" as Weekdays

Popout {
    id: root

    Subscription { onAdjust: delta => Weather.readers += delta }

    property date shown: new Date()
    property bool monthVisible: contentLimit >= 640 || (!Notifications.count && contentLimit >= 520)
    Component.onCompleted: Notifications.readHistory()
    readonly property var locale: Qt.locale()

    name: "calendar"
    cardWidth: 420

    RowLayout {
        id: dateHeader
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

        IconButton {
            keyboard: true
            Accessible.name: root.monthVisible ? "Hide calendar" : "Show calendar"
            icon: root.monthVisible ? "expand_less" : "calendar_month"
            onClicked: root.monthVisible = !root.monthVisible
        }
    }

    Box {
        id: calendar
        visible: root.monthVisible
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

                IconButton { keyboard: true; Accessible.name: "Previous month"; icon: "chevron_left"; onClicked: root.shown = new Date(root.shown.getFullYear(), root.shown.getMonth() - 1, 1) }
                IconButton { keyboard: true; Accessible.name: "Next month"; icon: "chevron_right"; onClicked: root.shown = new Date(root.shown.getFullYear(), root.shown.getMonth() + 1, 1) }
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
        id: toolbar
        width: parent.width

        Txt {
            Layout.fillWidth: true
            text: Notifications.count ? "Notifications  " + Notifications.count : "Notifications"
            font.weight: Font.DemiBold
        }

        IconButton {
            keyboard: true
            Accessible.name: "Mute repeated notifications"
            icon: "speed"
            highlighted: Settings.notificationBurstMuting
            onClicked: Settings.notificationBurstMuting = !Settings.notificationBurstMuting
        }

        IconButton {
            keyboard: true
            Accessible.name: "Do not disturb"
            icon: Settings.doNotDisturb ? "notifications_off" : "notifications_active"
            highlighted: Settings.doNotDisturb
            onClicked: Settings.doNotDisturb = !Settings.doNotDisturb
        }

        IconButton {
            keyboard: true
            Accessible.name: "Clear all notifications"
            icon: "clear_all"
            enabled: Notifications.count > 0
            opacity: enabled ? 1 : 0.35
            onClicked: Notifications.clearAll()
        }
    }

    MutedSenders { id: muted; width: parent.width }

    NotificationHistory {
        readonly property int reserved: dateHeader.height + toolbar.height + 2 * root.contentSpacing
            + (calendar.visible ? calendar.height + root.contentSpacing : 0)
            + (muted.visible ? muted.height + root.contentSpacing : 0)
        width: parent.width
        height: Math.min(contentHeight, Math.max(130, Math.min(420, root.contentLimit - reserved)))
    }

    EmptyState {
        visible: Notifications.count === 0
        width: parent.width
        icon: "notifications_none"
        detail: "No notifications"
    }
}
