pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    property string mode: "hourly"

    readonly property bool showDays: mode === "days"
    readonly property int coolest: Weather.days.reduce((lowest, day) => Math.min(lowest, day.min), Weather.low)
    readonly property int warmest: Weather.days.reduce((highest, day) => Math.max(highest, day.max), Weather.high)
    readonly property int span: Math.max(1, warmest - coolest)

    implicitWidth: 380
    implicitHeight: 116

    Txt {
        visible: !Weather.ready
        anchors.centerIn: parent
        text: "Forecast unavailable"
        color: Theme.textFaint
    }

    RowLayout {
        anchors.fill: parent
        spacing: 6
        opacity: root.showDays ? 0 : 1
        visible: opacity > 0

        Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }

        Repeater {
            model: Weather.hourly

            Box {
                id: hourSlot

                required property var modelData

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.surfaceHigh
                border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
                border.color: Theme.frame

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 3

                    Txt {
                        Layout.alignment: Qt.AlignHCenter
                        text: hourSlot.modelData.time
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSmall - 1
                        font.weight: Font.DemiBold
                    }

                    Icon {
                        Layout.alignment: Qt.AlignHCenter
                        name: hourSlot.modelData.icon
                        size: 24
                        filled: true
                        color: Theme.accentInk
                    }

                    Txt {
                        Layout.alignment: Qt.AlignHCenter
                        text: `${hourSlot.modelData.temp}°`
                        font.weight: Font.Bold
                    }

                    Txt {
                        Layout.alignment: Qt.AlignHCenter
                        text: `${hourSlot.modelData.rain}%`
                        color: hourSlot.modelData.rain >= 50 ? Theme.accentInk : Theme.textFaint
                        font.pixelSize: Theme.fontSmall - 2
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 4
        opacity: root.showDays ? 1 : 0
        visible: opacity > 0

        Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }

        Repeater {
            model: Weather.days

            RowLayout {
                id: day

                required property var modelData

                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                Txt {
                    Layout.preferredWidth: 46
                    text: day.modelData.label
                    font.weight: Font.Bold
                }

                Icon {
                    name: day.modelData.icon
                    size: 22
                    filled: true
                    color: Theme.accentInk
                }

                Txt {
                    Layout.fillWidth: true
                    text: day.modelData.condition
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                }

                Icon {
                    name: "water_drop"
                    size: 13
                    filled: day.modelData.rain >= 50
                    color: Theme.textFaint
                }

                Txt {
                    Layout.preferredWidth: 32
                    text: `${day.modelData.rain}%`
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall
                }

                Txt {
                    Layout.preferredWidth: 28
                    horizontalAlignment: Text.AlignRight
                    text: `${day.modelData.min}°`
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    Layout.preferredWidth: 76
                    Layout.preferredHeight: 7
                    radius: Theme.radiusFull
                    color: Theme.surfaceHigh
                    border.width: Theme.borderWidth > 1 ? 1 : 0
                    border.color: Theme.frame

                    Rectangle {
                        x: Math.min(parent.width - width, parent.width * (day.modelData.min - root.coolest) / root.span)
                        width: Math.max(height, parent.width * (day.modelData.max - day.modelData.min) / root.span)
                        height: parent.height
                        radius: Theme.radiusFull
                        color: Theme.accent
                        border.width: Theme.borderWidth > 1 ? 1 : 0
                        border.color: Theme.frame
                    }
                }

                Txt {
                    Layout.preferredWidth: 28
                    text: `${day.modelData.max}°`
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.Bold
                }
            }
        }
    }
}
