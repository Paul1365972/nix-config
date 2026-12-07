pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    property int scrubTarget: -1

    readonly property bool scrubbing: scrubTarget >= 0
    readonly property int shownPercent: scrubbing ? scrubTarget : Power.percent
    readonly property int shownTier: Power.tierFor(shownPercent, Power.plugged)
    readonly property var tierColors: [Theme.accent, Theme.accent, Theme.accent, Theme.secondary, Theme.warning, Theme.error]
    readonly property real shear: Math.tan(Theme.look.ribbonSkew * Math.PI / 180)
    readonly property var modes: [
        { key: "saver", label: "Saver", icon: "energy_savings_leaf" },
        { key: "balanced", label: "Balanced", icon: "balance" },
        { key: "boost", label: "Boost", icon: "bolt" }
    ]

    name: "battery"
    cardWidth: 390

    Component.onCompleted: {
        Hardware.watchers++;
        Firmware.watchers++;
    }
    Component.onDestruction: {
        Hardware.watchers--;
        Firmware.watchers--;
    }

    Plate {
        id: plate
        width: parent.width
        title: root.scrubbing ? "Forecast" : "Battery"
        subtitle: !Power.hasBattery ? "No battery" : Power.plugged ? "On charger" : "On battery"

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            OutlineText {
                text: Power.hasBattery ? `${root.shownPercent}%` : "AC"
                font.pixelSize: 52
                strokeWidth: plate.crisp ? 2.5 : 1
                fillColor: plate.bright ? plate.paper : plate.ink
                strokeColor: plate.bright ? plate.ink : plate.paper
            }

            Item { Layout.fillWidth: true }

            Stamp {
                Layout.rightMargin: 8
                text: Power.wordFor(root.shownPercent, Power.plugged)
                fill: root.tierColors[root.shownTier]
                angle: -7
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Icon {
                name: root.scrubbing ? "schedule" : Power.icon
                size: 18
                color: plate.ink
            }

            Txt {
                Layout.fillWidth: true
                text: root.scrubbing ? Power.forecastFor(root.scrubTarget) : Power.statusText
                color: plate.ink
                font.weight: Font.DemiBold
            }
        }
    }

    SectionTag {
        visible: Power.hasBattery
        width: parent.width
        text: "Charge gauge"
        detail: root.scrubbing ? `${root.scrubTarget}%` : "Hover to forecast"
    }

    Item {
        visible: Power.hasBattery
        width: parent.width
        height: 40

        Row {
            id: blocks
            anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
            spacing: 5

            Repeater {
                model: 10

                Item {
                    id: block

                    required property int index
                    readonly property real fillFraction: Math.max(0, Math.min(1, (Power.percent - index * 10) / 10))
                    readonly property bool targeted: root.scrubbing && index < root.scrubTarget / 10
                    readonly property bool hovered: root.scrubbing && index === root.scrubTarget / 10 - 1

                    width: (blocks.width - 9 * blocks.spacing) / 10
                    height: blocks.height
                    scale: hovered ? 1.14 : 1
                    transform: Matrix4x4 {
                        matrix: Qt.matrix4x4(1, root.shear, 0, -root.shear * block.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                    }

                    Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutBack } }

                    Rectangle {
                        anchors.fill: parent
                        radius: Math.min(4, Theme.radiusSmall)
                        color: block.targeted ? Qt.tint(Theme.surfaceHigh, Qt.alpha(root.tierColors[root.shownTier], 0.38)) : Theme.surfaceHigh
                        antialiasing: true
                    }

                    Rectangle {
                        visible: block.fillFraction > 0
                        width: parent.width * block.fillFraction
                        height: parent.height
                        radius: Math.min(4, Theme.radiusSmall)
                        color: root.tierColors[Power.tierIndex]
                        antialiasing: true
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: Math.min(4, Theme.radiusSmall)
                        color: "transparent"
                        border.width: block.targeted ? Math.max(1.5, Theme.borderWidth) : Theme.borderWidth > 1 ? Theme.borderWidth : 0
                        border.color: block.targeted && Theme.borderWidth <= 1 ? Theme.text : Theme.frame
                        antialiasing: true
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onPositionChanged: mouse => root.scrubTarget = Math.max(1, Math.min(10, Math.ceil((mouse.x - blocks.x) / blocks.width * 10))) * 10
            onExited: root.scrubTarget = -1
        }
    }

    BatteryFacts { width: parent.width }

    CoolingFacts { width: parent.width }

    FirmwareUpdates { width: parent.width }

    SectionTag {
        width: parent.width
        text: "Power mode"
        detail: Shell.powerSaving ? "Motion paused" : ""
    }

    Segmented {
        width: parent.width
        options: Power.hasBoost ? root.modes : root.modes.slice(0, 2)
        currentKey: Power.powerMode
        onSelected: key => Power.setPowerMode(key)
    }
}
