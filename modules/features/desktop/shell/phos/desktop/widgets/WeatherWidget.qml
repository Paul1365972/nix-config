pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

WidgetCard {
    id: root

    Subscription { active: root.host.exposed; onAdjust: delta => Weather.readers += delta }

    implicitWidth: 300
    implicitHeight: column.implicitHeight + 24

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 12 }
        spacing: 8

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 74
            radius: 14
            color: Theme.bannerTint
            border.width: Theme.borderWidth
            border.color: Theme.frame

            RowLayout {
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                spacing: 10

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Txt {
                        Layout.fillWidth: true
                        text: (Weather.ready ? Weather.condition : "WEATHER").toUpperCase()
                        font.pixelSize: 10
                        font.weight: Font.ExtraBold
                        color: Qt.alpha(root.bannerInk, 0.72)
                    }

                    RowLayout {
                        spacing: 6

                        Readout {
                            text: Weather.ready ? `${Math.round(Weather.temperature)}°C` : "--°C"
                            horizontalAlignment: Text.AlignLeft
                            font.family: Theme.displayFamily
                            font.pixelSize: 30
                            font.weight: Font.ExtraBold
                            color: root.bannerInk
                        }

                        Column {
                            visible: Weather.ready
                            Readout { text: `↑ ${Math.round(Weather.high)}°`; horizontalAlignment: Text.AlignLeft; font.pixelSize: 10; font.weight: Font.Bold; color: Qt.alpha(root.bannerInk, 0.78) }
                            Readout { text: `↓ ${Math.round(Weather.low)}°`; horizontalAlignment: Text.AlignLeft; font.pixelSize: 10; font.weight: Font.Bold; color: Qt.alpha(root.bannerInk, 0.78) }
                        }
                    }
                }

                Rectangle {
                    implicitWidth: 46
                    implicitHeight: 46
                    radius: 23
                    color: root.pillFill

                    Icon {
                        anchors.centerIn: parent
                        name: Weather.icon
                        size: 26
                        color: root.pillInk
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 24
            radius: 999
            color: root.pillFill

            RowLayout {
                anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                spacing: 5

                Icon { name: "location_on"; size: 13; color: Theme.accent }
                Txt {
                    Layout.fillWidth: true
                    text: Weather.locationName !== "" ? Weather.locationName : "Local Weather"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: root.pillInk
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            StatTile { label: "HUMIDITY"; value: Weather.ready ? `${Weather.humidity}%` : "--" }
            StatTile { label: "WIND"; value: Weather.ready ? `${Weather.windKmph} km/h` : "--" }
            StatTile { label: "UV"; value: Weather.ready ? `${Weather.uvIndex}` : "--" }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: Weather.hourly.length > 0
            spacing: 4

            Repeater {
                model: Weather.hourly.slice(0, 6)

                Rectangle {
                    id: slotBox
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 44
                    radius: 9
                    color: Theme.surfaceHigh
                    border.width: 1
                    border.color: Qt.alpha(Theme.frame, 0.32)

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0

                        Icon {
                            Layout.alignment: Qt.AlignHCenter
                            name: slotBox.modelData.icon ?? "partly_cloudy_day"
                            size: 13
                            color: Theme.accentInk
                        }
                        Readout {
                            Layout.alignment: Qt.AlignHCenter
                            text: `${slotBox.modelData.temp}°`
                            font.pixelSize: 10
                            font.weight: Font.ExtraBold
                            color: Theme.text
                        }
                        Txt {
                            Layout.alignment: Qt.AlignHCenter
                            text: (slotBox.modelData.time ?? "").slice(0, 2)
                            font.pixelSize: 8
                            color: Theme.textMuted
                        }
                    }
                }
            }
        }
    }

    component StatTile: Rectangle {
        id: stat
        property string label
        property string value

        Layout.fillWidth: true
        implicitHeight: 42
        radius: 10
        color: Theme.surfaceHigh
        border.width: 1.5
        border.color: Theme.outline

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 0

            Txt {
                Layout.alignment: Qt.AlignHCenter
                text: stat.label
                font.pixelSize: 8
                font.weight: Font.ExtraBold
                color: Theme.textMuted
            }
            Readout {
                Layout.alignment: Qt.AlignHCenter
                text: stat.value
                font.pixelSize: 12
                font.weight: Font.ExtraBold
                color: Theme.text
            }
        }
    }
}
