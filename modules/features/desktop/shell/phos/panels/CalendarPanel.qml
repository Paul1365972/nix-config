pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    property date shown: new Date()

    name: "calendar"
    cardWidth: 420
    onOpenChanged: {
        if (open)
            shown = new Date();
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    RowLayout {
        width: parent.width
        spacing: 14

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Txt {
                text: Qt.formatDateTime(clock.date, "dddd")
                color: Theme.accent
                font.weight: Font.DemiBold
            }

            Txt {
                text: Qt.formatDateTime(clock.date, "d MMMM yyyy")
                font.pixelSize: Theme.fontTitle + 2
                font.weight: Font.DemiBold
            }
        }

        RowLayout {
            visible: Weather.ready
            spacing: 8

            Icon {
                name: Weather.icon
                size: 30
                color: Theme.accent
            }

            ColumnLayout {
                spacing: 0

                Txt {
                    text: `${Math.round(Weather.temperature)}°`
                    font.pixelSize: Theme.fontTitle + 2
                    font.weight: Font.DemiBold
                }

                Txt {
                    text: Weather.condition
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    Layout.maximumWidth: 120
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
                    text: Qt.formatDate(root.shown, "MMMM yyyy")
                    font.weight: Font.DemiBold
                }

                IconButton {
                    icon: "chevron_left"
                    onClicked: root.shown = new Date(root.shown.getFullYear(), root.shown.getMonth() - 1, 1)
                }

                IconButton {
                    icon: "chevron_right"
                    onClicked: root.shown = new Date(root.shown.getFullYear(), root.shown.getMonth() + 1, 1)
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                rowSpacing: 2
                columnSpacing: 2

                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

                    Txt {
                        required property string modelData

                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: Theme.textFaint
                        font.pixelSize: Theme.fontSmall
                    }
                }

                Repeater {
                    model: 42

                    Item {
                        id: day

                        required property int index
                        readonly property date first: new Date(root.shown.getFullYear(), root.shown.getMonth(), 1)
                        readonly property date value: new Date(first.getFullYear(), first.getMonth(), 1 - ((first.getDay() + 6) % 7) + index)
                        readonly property bool inMonth: value.getMonth() === root.shown.getMonth()
                        readonly property bool today: value.toDateString() === clock.date.toDateString()

                        Layout.fillWidth: true
                        implicitHeight: 32

                        Rectangle {
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            radius: 15
                            color: day.today ? Theme.accent : "transparent"
                        }

                        Txt {
                            anchors.centerIn: parent
                            text: day.value.getDate()
                            color: day.today ? Theme.onAccent : day.inMonth ? Theme.text : Theme.textFaint
                            font.weight: day.today ? Font.DemiBold : Font.Normal
                        }
                    }
                }
            }
        }
    }

    RowLayout {
        width: parent.width

        Txt {
            Layout.fillWidth: true
            text: Notifications.count > 0 ? `Notifications · ${Notifications.count}` : "No notifications"
            font.weight: Font.DemiBold
        }

        IconButton {
            icon: Settings.doNotDisturb ? "notifications_off" : "notifications_active"
            highlighted: Settings.doNotDisturb
            onClicked: Settings.doNotDisturb = !Settings.doNotDisturb
        }

        IconButton {
            visible: Notifications.count > 0
            icon: "clear_all"
            onClicked: Notifications.clearAll()
        }
    }

    ListView {
        id: list

        width: parent.width
        height: Math.min(contentHeight, 320)
        visible: root.open && Notifications.count > 0
        model: root.open ? Notifications.history : []
        spacing: 6
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        delegate: NotificationCard {
            required property Notification modelData

            width: list.width
            notification: modelData
            compact: true
        }
    }
}
