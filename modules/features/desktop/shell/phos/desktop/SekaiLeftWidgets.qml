pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    property date shownMonth: new Date()
    readonly property int cardWidth: 300
    readonly property var swatches: [
        { label: "INK", color: Theme.frame },
        { label: "POP", color: Theme.accent },
        { label: "SKY", color: Theme.secondary },
        { label: "ROSE", color: Theme.bannerTint },
        { label: "LILAC", color: Theme.bannerSecondary }
    ]

    function hexLabel(c: color): string {
        return c.toString().slice(1, 7).toUpperCase();
    }

    spacing: 14

    SekaiCard {
        implicitWidth: root.cardWidth
        implicitHeight: weatherCol.implicitHeight + 24

        ColumnLayout {
            id: weatherCol
            anchors { fill: parent; margins: 12 }
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 74
                radius: 14
                color: Theme.bannerTint
                border.width: 2
                border.color: Theme.frame

                RowLayout {
                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Txt {
                            text: (Weather.ready ? Weather.condition : "WEATHER").toUpperCase()
                            font.pixelSize: 10
                            font.weight: Font.ExtraBold
                            color: Theme.textMuted
                        }

                        RowLayout {
                            spacing: 6

                            Txt {
                                text: Weather.ready ? `${Math.round(Weather.temperature)}°C` : "--°C"
                                font.family: Theme.displayFamily
                                font.pixelSize: 30
                                font.weight: Font.ExtraBold
                                color: Theme.frame
                            }

                            Column {
                                visible: Weather.ready
                                Txt { text: `↑ ${Math.round(Weather.tempMax)}°`; font.pixelSize: 10; font.weight: Font.Bold; color: Theme.textMuted }
                                Txt { text: `↓ ${Math.round(Weather.tempMin)}°`; font.pixelSize: 10; font.weight: Font.Bold; color: Theme.textMuted }
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 46
                        implicitHeight: 46
                        radius: 23
                        color: Theme.frame

                        Icon {
                            anchors.centerIn: parent
                            name: Weather.icon
                            size: 26
                            color: "#ffffff"
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 24
                radius: 999
                color: Theme.frame

                RowLayout {
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    spacing: 5

                    Icon { name: "location_on"; size: 13; color: Theme.accent }
                    Txt {
                        Layout.fillWidth: true
                        text: Weather.areaName !== "" ? Weather.areaName : "Local Weather"
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        color: "#ffffff"
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                StatTile { label: "HUMIDITY"; value: Weather.ready ? `${Weather.humidity}%` : "--" }
                StatTile { label: "WIND"; value: Weather.ready ? `${Weather.windKmph} km/h` : "--" }
                StatTile { label: "UV INDEX"; value: Weather.ready ? `${Weather.uvIndex}` : "--" }
            }

            RowLayout {
                Layout.fillWidth: true
                visible: Weather.hourly.length > 0
                spacing: 4

                Repeater {
                    model: Weather.hourly

                    Rectangle {
                        id: slotBox
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 44
                        radius: 9
                        color: Theme.surfaceHigh
                        border.width: 1
                        border.color: Qt.alpha(Theme.frame, 0.3)

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 0

                            Icon {
                                Layout.alignment: Qt.AlignHCenter
                                name: slotBox.modelData.icon
                                size: 13
                                color: Theme.accentInk
                            }
                            Txt {
                                Layout.alignment: Qt.AlignHCenter
                                text: `${slotBox.modelData.temp}°`
                                font.pixelSize: 10
                                font.weight: Font.ExtraBold
                                color: Theme.frame
                            }
                            Txt {
                                Layout.alignment: Qt.AlignHCenter
                                text: slotBox.modelData.time.slice(0, 2)
                                font.pixelSize: 8
                                color: Theme.textMuted
                            }
                        }
                    }
                }
            }
        }
    }

    SekaiCard {
        implicitWidth: root.cardWidth
        implicitHeight: calCol.implicitHeight + 22

        ColumnLayout {
            id: calCol
            anchors { fill: parent; margins: 12 }
            spacing: 6

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 42
                radius: 12
                color: Theme.bannerSecondary
                border.width: 2
                border.color: Theme.frame

                RowLayout {
                    anchors { fill: parent; leftMargin: 10; rightMargin: 8 }
                    spacing: 6

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: -2

                        Txt {
                            text: `${root.shownMonth.getFullYear()}`
                            font.pixelSize: 9
                            font.weight: Font.ExtraBold
                            color: Theme.textMuted
                        }

                        Txt {
                            text: root.shownMonth.toLocaleDateString(Qt.locale(), "MMMM")
                            font.pixelSize: 17
                            font.weight: Font.ExtraBold
                            color: Theme.frame
                        }
                    }

                    IconButton {
                        implicitWidth: 26
                        implicitHeight: 26
                        restColor: Theme.frame
                        icon: "chevron_left"
                        iconSize: 16
                        iconColor: "#ffffff"
                        onClicked: root.shownMonth = new Date(root.shownMonth.getFullYear(), root.shownMonth.getMonth() - 1, 1)
                    }

                    IconButton {
                        implicitWidth: 26
                        implicitHeight: 26
                        restColor: Theme.frame
                        icon: "chevron_right"
                        iconSize: 16
                        iconColor: "#ffffff"
                        onClicked: root.shownMonth = new Date(root.shownMonth.getFullYear(), root.shownMonth.getMonth() + 1, 1)
                    }
                }
            }

            Controls.DayOfWeekRow {
                Layout.fillWidth: true
                Layout.preferredHeight: 18

                delegate: Txt {
                    required property string shortName
                    text: shortName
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
                        color: dayCell.today ? Theme.frame : dayCell.month === monthGrid.month ? Theme.text : Qt.alpha(Theme.textMuted, 0.4)
                    }
                }
            }
        }
    }

    SekaiCard {
        implicitWidth: root.cardWidth
        implicitHeight: palCol.implicitHeight + 22

        ColumnLayout {
            id: palCol
            anchors { fill: parent; margins: 12 }
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Icon { name: "palette"; size: 17; color: Theme.accentInk }
                Txt { Layout.fillWidth: true; text: "Palette"; font.weight: Font.ExtraBold; color: Theme.frame }

                Clickable {
                    implicitWidth: 82
                    implicitHeight: 24
                    radius: 999
                    restColor: Theme.bannerTint
                    showBorder: true
                    onClicked: Shell.toggle("style", Shell.focusedScreen)

                    Txt {
                        anchors.centerIn: parent
                        text: "Wallpapers"
                        font.pixelSize: 10
                        font.weight: Font.ExtraBold
                        color: Theme.frame
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: root.swatches

                    Rectangle {
                        id: swatch
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 54
                        radius: 10
                        color: modelData.color
                        border.width: 2
                        border.color: Theme.frame

                        Txt {
                            anchors.centerIn: parent
                            text: root.hexLabel(swatch.modelData.color)
                            font.pixelSize: 9
                            font.weight: Font.ExtraBold
                            color: swatch.modelData.label === "INK" ? "#ffffff" : Theme.frame
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Clickable {
                    Layout.fillWidth: true
                    implicitHeight: 28
                    radius: 999
                    restColor: Theme.surfaceHigh
                    highlighted: Settings.accentFromWallpaper && Wallpapers.usingImage
                    showBorder: true
                    onClicked: Settings.accentFromWallpaper = !Settings.accentFromWallpaper

                    Txt {
                        anchors.centerIn: parent
                        text: Settings.accentFromWallpaper ? "Wallpaper Tint: On" : "Wallpaper Tint: Off"
                        font.pixelSize: 10
                        font.weight: Font.ExtraBold
                        color: Theme.frame
                    }
                }

                Clickable {
                    implicitWidth: 96
                    implicitHeight: 28
                    radius: 999
                    restColor: Theme.frame
                    onClicked: Settings.wallpaperTransition = Settings.wallpaperTransition === "scan" ? "contagion" : "scan"

                    Txt {
                        anchors.centerIn: parent
                        text: `FX: ${Settings.wallpaperTransition === "scan" ? "Scan" : "Colony"}`
                        font.pixelSize: 10
                        font.weight: Font.ExtraBold
                        color: "#ffffff"
                    }
                }
            }
        }
    }

    component SekaiCard: Item {
        default property alias body: surface.data

        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: parent.height
            radius: 18
            color: Theme.shadowColor
        }

        Rectangle {
            id: surface
            anchors.fill: parent
            radius: 18
            color: Theme.surface
            border.width: 2
            border.color: Theme.frame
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
        border.color: Theme.frame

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
            Txt {
                Layout.alignment: Qt.AlignHCenter
                text: stat.value
                font.pixelSize: 12
                font.weight: Font.ExtraBold
                color: Theme.frame
            }
        }
    }
}
