pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    property bool showWeatherPill: true
    readonly property string timeText: Qt.formatDateTime(Shell.now, "HHmm")
    readonly property int todayIndex: (Shell.now.getDay() + 6) % 7
    readonly property var dayLabels: ["MO", "DI", "MI", "DO", "FR", "SA", "SO"]

    implicitWidth: Math.max(clockCard.implicitWidth, showWeatherPill ? weatherPill.implicitWidth : 0) + 2
    implicitHeight: stack.implicitHeight + 6

    ColumnLayout {
        id: stack
        spacing: 14

        Item {
            id: clockCard
            implicitWidth: 320
            implicitHeight: clockColumn.implicitHeight + 32

            Rectangle {
                x: 0
                y: 5
                width: parent.width
                height: parent.height
                radius: 20
                color: Theme.shadowColor
            }

            Rectangle {
                anchors.fill: parent
                radius: 20
                color: Theme.surface
                border.width: 2
                border.color: Theme.frame

                ColumnLayout {
                    id: clockColumn
                    anchors { fill: parent; margins: 16 }
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true

                        Rectangle {
                            implicitWidth: dateBadgeRow.implicitWidth + 18
                            implicitHeight: 28
                            radius: 999
                            color: Theme.bannerTint
                            border.width: 2
                            border.color: Theme.frame

                            RowLayout {
                                id: dateBadgeRow
                                anchors.centerIn: parent
                                spacing: 6

                                Txt {
                                    text: Shell.now.toLocaleDateString(Qt.locale(), "dddd · d. MMM")
                                    font.pixelSize: Theme.fontSmall + 1
                                    font.weight: Font.ExtraBold
                                    color: Theme.text
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            implicitWidth: 48
                            implicitHeight: 26
                            radius: 999
                            color: Theme.frame

                            Txt {
                                anchors.centerIn: parent
                                text: "24H"
                                font.pixelSize: Theme.fontSmall - 1
                                font.weight: Font.ExtraBold
                                color: "#ffffff"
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
                        Layout.fillWidth: true
                        spacing: 4

                        Repeater {
                            model: root.dayLabels

                            Rectangle {
                                id: dayPill
                                required property string modelData
                                required property int index
                                readonly property bool isToday: index === root.todayIndex

                                Layout.fillWidth: true
                                implicitHeight: 24
                                radius: 999
                                color: isToday ? Theme.frame : Theme.surfaceHigh
                                border.width: isToday ? 0 : 1
                                border.color: Qt.alpha(Theme.frame, 0.25)

                                Txt {
                                    anchors.centerIn: parent
                                    text: dayPill.modelData
                                    font.pixelSize: 10
                                    font.weight: Font.ExtraBold
                                    color: dayPill.isToday ? "#ffffff" : Theme.textMuted
                                }
                            }
                        }
                    }
                }
            }
        }

        Item {
            id: weatherPill
            visible: root.showWeatherPill && (Weather.ready || Media.active)
            implicitWidth: pillRow.implicitWidth + 28
            implicitHeight: 44

            Rectangle {
                x: 0
                y: 4
                width: parent.width
                height: parent.height
                radius: 999
                color: Theme.shadowColor
            }

            Rectangle {
                anchors.fill: parent
                radius: 999
                color: Theme.surface
                border.width: 2
                border.color: Theme.frame

                RowLayout {
                    id: pillRow
                    anchors.centerIn: parent
                    spacing: 12

                    RowLayout {
                        visible: Weather.ready
                        spacing: 6

                        Icon { name: Weather.icon; size: 20; color: Theme.accentInk }
                        Txt {
                            text: `${Math.round(Weather.temperature)}° ${Weather.condition}`
                            font.weight: Font.Bold
                            color: Theme.text
                        }
                    }

                    Rectangle {
                        visible: Weather.ready && Media.active
                        implicitWidth: 2
                        implicitHeight: 16
                        color: Qt.alpha(Theme.frame, 0.25)
                    }

                    RowLayout {
                        visible: Media.active
                        spacing: 6

                        Icon { name: Media.player?.isPlaying ? "graphic_eq" : "music_note"; size: 18; color: Theme.frame }
                        Txt {
                            Layout.maximumWidth: 190
                            text: Media.player?.trackTitle ?? ""
                            font.weight: Font.Bold
                            color: Theme.text
                        }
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

        implicitWidth: 58
        implicitHeight: 72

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
            color: tile.dark ? Theme.frame : Theme.bannerTint
            border.width: 2
            border.color: Theme.frame

            Rectangle {
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                height: 2
                color: tile.dark ? Qt.alpha("#000000", 0.28) : Qt.alpha(Theme.frame, 0.22)
            }

            Txt {
                anchors.centerIn: parent
                text: tile.digit
                font.family: Theme.displayFamily
                font.pixelSize: 42
                font.weight: Font.ExtraBold
                color: tile.dark ? "#ffffff" : Theme.text
            }
        }
    }
}
