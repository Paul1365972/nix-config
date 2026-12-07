pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

WidgetCard {
    id: root

    readonly property int shownApplications: 3

    implicitWidth: 300
    implicitHeight: 192

    Component.onCompleted: ScreenTime.readers++
    Component.onDestruction: ScreenTime.readers--

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 12 }
        spacing: 8

        WidgetHeading {
            Layout.fillWidth: true
            icon: "hourglass_top"
            title: "Screen time"
            detail: ScreenTime.answered ? "Active today" : ScreenTime.failure || "Asking ActivityWatch"
            badge: ScreenTime.answered ? ScreenTime.format(ScreenTime.todaySeconds) : ""
        }

        DayBars {
            Layout.fillWidth: true
            Layout.fillHeight: true
            days: ScreenTime.days
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Repeater {
                model: root.shownApplications

                RowLayout {
                    id: entry

                    required property int index
                    readonly property var usage: ScreenTime.today.applications[index] ?? null

                    Layout.fillWidth: true
                    Layout.preferredHeight: 22
                    spacing: 8

                    Txt {
                        Layout.fillWidth: true
                        Layout.leftMargin: 4
                        text: entry.usage ? ScreenTime.application(entry.usage.name).name : ""
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSmall
                        font.weight: Font.DemiBold
                    }

                    Txt {
                        Layout.rightMargin: 4
                        text: entry.usage ? ScreenTime.format(entry.usage.seconds) : ""
                        color: Theme.textFaint
                        font.pixelSize: Theme.fontSmall - 1
                    }
                }
            }
        }
    }
}
