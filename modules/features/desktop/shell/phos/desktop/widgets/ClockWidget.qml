pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."
import "../../services/Weekdays.js" as Weekdays

WidgetCard {
    id: root

    readonly property string timeText: Qt.formatDateTime(Shell.now, "HHmm")
    readonly property var locale: Qt.locale()
    readonly property var week: Weekdays.order(locale)

    implicitWidth: 320
    implicitHeight: column.implicitHeight + 28

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 14 }
        spacing: 12

        RowLayout {
            Layout.fillWidth: true

            Rectangle {
                implicitWidth: dateLabel.implicitWidth + 18
                implicitHeight: 26
                radius: 999
                color: Theme.bannerTint
                border.width: Theme.borderWidth
                border.color: Theme.frame

                Txt {
                    id: dateLabel
                    anchors.centerIn: parent
                    text: Shell.now.toLocaleDateString(Qt.locale(), "dddd · d. MMM")
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.ExtraBold
                    color: root.bannerInk
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                implicitWidth: 46
                implicitHeight: 24
                radius: 999
                color: root.pillFill

                Txt {
                    anchors.centerIn: parent
                    text: "24H"
                    font.pixelSize: Theme.fontSmall - 1
                    font.weight: Font.ExtraBold
                    color: root.pillInk
                }
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 7

            FlipDigit { digit: root.timeText.charAt(0); dark: true; tilt: -2.5 }
            FlipDigit { digit: root.timeText.charAt(1); dark: true; tilt: 1.5 }

            Column {
                spacing: 10
                Layout.leftMargin: 2
                Layout.rightMargin: 2

                Rectangle {
                    width: 8
                    height: 8
                    rotation: 45
                    color: Theme.accent
                    border.width: 1.5
                    border.color: Theme.frame
                }

                Rectangle {
                    width: 8
                    height: 8
                    rotation: 45
                    color: Theme.secondary
                    border.width: 1.5
                    border.color: Theme.frame
                }
            }

            FlipDigit { digit: root.timeText.charAt(2); dark: false; tilt: -1.5 }
            FlipDigit { digit: root.timeText.charAt(3); dark: false; tilt: 2.5 }
        }

        RowLayout {
            visible: root.options.week
            Layout.fillWidth: true
            spacing: 4

            Repeater {
                model: root.week

                Rectangle {
                    id: dayPill
                    required property int modelData
                    readonly property bool isToday: modelData === Shell.now.getDay()

                    Layout.fillWidth: true
                    implicitHeight: 24
                    radius: 999
                    color: isToday ? root.pillFill : Theme.surfaceHigh
                    border.width: isToday ? 0 : 1
                    border.color: Qt.alpha(Theme.frame, 0.25)

                    Txt {
                        anchors.centerIn: parent
                        text: Weekdays.shortName(root.locale, dayPill.modelData).toUpperCase()
                        font.pixelSize: 10
                        font.weight: Font.ExtraBold
                        color: dayPill.isToday ? root.pillInk : Theme.textMuted
                    }
                }
            }
        }
    }

    component FlipDigit: Item {
        id: tile
        property string digit: "0"
        property bool dark: true
        property real tilt: 0

        implicitWidth: 56
        implicitHeight: 68

        Rectangle {
            x: 0
            y: 4
            width: parent.width
            height: parent.height
            radius: 13
            rotation: tile.tilt
            color: Theme.shadowColor
            opacity: 0.45
        }

        Rectangle {
            anchors.fill: parent
            radius: 13
            rotation: tile.tilt
            color: tile.dark ? root.pillFill : Theme.bannerTint
            border.width: Theme.borderWidth
            border.color: Theme.frame

            Rectangle {
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                height: 2
                color: tile.dark ? Qt.alpha("#000000", 0.28) : Qt.alpha(root.bannerInk, 0.22)
            }

            Txt {
                anchors.centerIn: parent
                text: tile.digit
                font.family: Theme.displayFamily
                font.pixelSize: 40
                font.weight: Font.ExtraBold
                color: tile.dark ? root.pillInk : root.bannerInk
            }
        }
    }
}
