pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    Subscription { onAdjust: delta => Weather.readers += delta }

    property string forecastMode: "hourly"

    readonly property var compassPoints: ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
    readonly property string windFrom: compassPoints[Math.round(Weather.windDegree / 45) % 8]

    name: "weather"
    cardWidth: 410

    Plate {
        id: plate
        width: parent.width
        title: Weather.ready ? Weather.condition : "Weather"
        subtitle: Weather.ready ? `Updated ${Weather.updatedAt}` : "Fetching forecast"

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            OutlineText {
                text: Weather.ready ? `${Math.round(Weather.temperature)}°` : "--°"
                font.pixelSize: 56
                strokeWidth: plate.crisp ? 2.5 : 1
                fillColor: plate.bright ? plate.paper : plate.ink
                strokeColor: plate.bright ? plate.ink : plate.paper
            }

            ColumnLayout {
                visible: Weather.ready
                spacing: 0

                Txt { text: `↑ ${Weather.high}°`; color: plate.ink; font.weight: Font.Bold }
                Txt { text: `↓ ${Weather.low}°`; color: plate.inkMuted; font.weight: Font.Bold }
            }

            Item { Layout.fillWidth: true }

            Icon {
                Layout.rightMargin: 6
                name: Weather.icon
                size: 58
                filled: true
                color: plate.ink
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.maximumWidth: plate.width - 80
                implicitWidth: place.implicitWidth + 20
                implicitHeight: 28
                radius: Theme.radiusFull
                color: Qt.alpha(plate.ink, 0.12)

                RowLayout {
                    id: place
                    anchors { fill: parent; leftMargin: 8; rightMargin: 12 }
                    spacing: 4

                    Icon { name: "location_on"; size: 15; filled: true; color: plate.ink }

                    Txt {
                        Layout.fillWidth: true
                        text: Weather.locationName || "Locating"
                        color: plate.ink
                        font.pixelSize: Theme.fontSmall
                        font.weight: Font.DemiBold
                    }
                }
            }

            Item { Layout.fillWidth: true }

            IconButton {
                id: refreshButton
                implicitWidth: 28
                implicitHeight: 28
                icon: "refresh"
                iconSize: 18
                iconColor: plate.ink
                onClicked: {
                    if (Theme.animate)
                        spin.restart();
                    Weather.refresh();
                }

                RotationAnimator {
                    id: spin
                    target: refreshButton
                    from: 0
                    to: 360
                    duration: 600
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    RowLayout {
        width: parent.width
        spacing: 8

        MetricTile {
            label: "Humidity"
            value: Weather.ready ? `${Weather.humidity}%` : "--"
            level: Weather.humidity / 100
        }

        MetricTile {
            label: "Wind"
            value: Weather.ready ? `${Weather.windKmph}` : "--"
            unit: Weather.ready ? `km/h ${root.windFrom}` : ""

            Icon {
                name: "navigation"
                size: 22
                filled: true
                color: Theme.accentInk
                rotation: Weather.windDegree

                Behavior on rotation { RotationAnimation { direction: RotationAnimation.Shortest; duration: Theme.durationSlow } }
            }
        }

        MetricTile {
            label: "UV"
            value: Weather.ready ? `${Weather.uvIndex}` : "--"

            Row {
                spacing: 3

                Repeater {
                    model: 5

                    Rectangle {
                        required property int index
                        readonly property bool lit: index < Math.min(5, Math.ceil(Weather.uvIndex / 2))

                        width: 7
                        height: 7
                        radius: Theme.radiusFull
                        color: lit ? (index >= 3 ? Theme.error : index >= 2 ? Theme.warning : Theme.accent) : "transparent"
                        border.width: lit && Theme.borderWidth <= 1 ? 0 : 1
                        border.color: lit ? Theme.frame : Theme.textFaint
                    }
                }
            }
        }
    }

    Box {
        width: parent.width
        height: 46
        color: "transparent"
        border.width: Theme.borderWidth
        border.color: Theme.outline

        RowLayout {
            anchors.fill: parent
            spacing: 0

            StripCell { label: "Feels like"; value: Weather.ready ? `${Weather.feelsLike}°` : "--" }
            Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 22; color: Theme.outline }
            StripCell { label: "Pressure"; value: Weather.ready ? `${Weather.pressure} hPa` : "--" }
            Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 22; color: Theme.outline }
            StripCell { label: "Visibility"; value: Weather.ready ? `${Weather.visibility} km` : "--" }
        }
    }

    RowLayout {
        width: parent.width
        spacing: 10

        SectionTag {
            Layout.fillWidth: true
            text: "Forecast"
        }

        Segmented {
            Layout.preferredWidth: 164
            Layout.preferredHeight: 30
            options: [{ key: "hourly", label: "Hourly" }, { key: "days", label: "Days" }]
            currentKey: root.forecastMode
            onSelected: key => root.forecastMode = key
        }
    }

    WeatherForecast {
        width: parent.width
        mode: root.forecastMode
    }

    component MetricTile: ClippingRectangle {
        id: tile

        property string label
        property string value
        property string unit
        property real level: 0
        default property alias decoration: corner.data

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: 76
        radius: Theme.radius
        color: Theme.surfaceHigh
        border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
        border.color: Theme.frame

        Rectangle {
            visible: tile.level > 0
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: parent.height * Math.min(1, tile.level)
            color: Qt.alpha(Theme.secondary, 0.22)

            Behavior on height { NumberAnimation { duration: Theme.durationSlow; easing.type: Easing.OutCubic } }
        }

        Txt {
            anchors { left: parent.left; top: parent.top; leftMargin: 10; topMargin: 8 }
            text: tile.label.toUpperCase()
            color: Theme.textMuted
            font.pixelSize: 10
            font.weight: Font.ExtraBold
            font.letterSpacing: 1
        }

        Item {
            id: corner
            anchors { right: parent.right; top: parent.top; rightMargin: 10; topMargin: 8 }
            width: childrenRect.width
            height: childrenRect.height
        }

        Row {
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: 10; bottomMargin: 8 }
            spacing: 4

            Txt {
                id: figure
                text: tile.value
                font.pixelSize: Theme.fontTitle + 5
                font.weight: Font.Bold
            }

            Txt {
                anchors.baseline: figure.baseline
                text: tile.unit
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall - 1
                font.weight: Font.DemiBold
            }
        }
    }

    component StripCell: Item {
        id: cell

        property string label
        property string value

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1

        Column {
            anchors.centerIn: parent

            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: cell.label.toUpperCase()
                color: Theme.textFaint
                font.pixelSize: 9
                font.weight: Font.ExtraBold
                font.letterSpacing: 1
            }

            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: cell.value
                font.pixelSize: Theme.fontSmall + 1
                font.weight: Font.Bold
            }
        }
    }
}
