pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import qs.theme
import qs.components
import ".."
import "../../services/Weekdays.js" as Weekdays

WidgetCard {
    id: root

    property date shownMonth: new Date()
    readonly property var locale: Qt.locale()

    implicitWidth: 300
    implicitHeight: column.implicitHeight + 22

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 12 }
        spacing: 6

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 42
            radius: 12
            color: Theme.bannerSecondary
            border.width: Theme.borderWidth
            border.color: Theme.frame

            RowLayout {
                anchors { fill: parent; leftMargin: 10; rightMargin: 8 }
                spacing: 6

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: -2

                    Txt {
                        Layout.fillWidth: true
                        text: `${root.shownMonth.getFullYear()}`
                        font.pixelSize: 9
                        font.weight: Font.ExtraBold
                        color: Qt.alpha(root.bannerInk, 0.72)
                    }

                    Txt {
                        Layout.fillWidth: true
                        text: root.shownMonth.toLocaleDateString(root.locale, "MMMM")
                        font.pixelSize: 17
                        font.weight: Font.ExtraBold
                        color: root.bannerInk
                    }
                }

                IconButton {
                    implicitWidth: 26
                    implicitHeight: 26
                    restColor: root.pillFill
                    icon: "chevron_left"
                    iconSize: 16
                    iconColor: root.pillInk
                    onClicked: root.shownMonth = new Date(root.shownMonth.getFullYear(), root.shownMonth.getMonth() - 1, 1)
                }

                IconButton {
                    implicitWidth: 26
                    implicitHeight: 26
                    restColor: root.pillFill
                    icon: "chevron_right"
                    iconSize: 16
                    iconColor: root.pillInk
                    onClicked: root.shownMonth = new Date(root.shownMonth.getFullYear(), root.shownMonth.getMonth() + 1, 1)
                }
            }
        }

        Controls.DayOfWeekRow {
            Layout.fillWidth: true
            Layout.preferredHeight: 18
            locale: root.locale

            delegate: Txt {
                required property int day
                text: Weekdays.shortName(root.locale, day)
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: 10
                font.weight: Font.ExtraBold
                color: Theme.textMuted
            }
        }

        Controls.MonthGrid {
            id: monthGrid
            Layout.fillWidth: true
            Layout.preferredHeight: 138
            locale: root.locale
            month: root.shownMonth.getMonth()
            year: root.shownMonth.getFullYear()

            delegate: Item {
                id: dayCell
                required property int day
                required property int month
                required property bool today

                Rectangle {
                    anchors.centerIn: parent
                    visible: dayCell.today
                    width: 26
                    height: 22
                    radius: 8
                    color: Theme.bannerTint
                    border.width: 2
                    border.color: Theme.frame
                }

                Txt {
                    anchors.centerIn: parent
                    text: dayCell.day
                    font.pixelSize: 11
                    font.weight: dayCell.today ? Font.ExtraBold : Font.Bold
                    color: dayCell.today ? root.bannerInk : dayCell.month === monthGrid.month ? Theme.text : Qt.alpha(Theme.textMuted, 0.4)
                }
            }
        }
    }
}
