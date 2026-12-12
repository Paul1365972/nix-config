pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Column {
    id: root

    property int scrubTarget: -1

    readonly property bool scrubbing: scrubTarget >= 0
    readonly property int shownPercent: scrubbing ? scrubTarget : Power.percent
    function gaugeColor(percent: int): color {
        return percent < 20 ? Theme.error : percent < 35 ? Theme.warning : percent < 60 ? Theme.secondary : Theme.accent;
    }

    spacing: Theme.spacing + 4

    Component.onCompleted: {
        Hardware.watchers++;
        Firmware.watchers++;
    }
    Component.onDestruction: {
        Hardware.watchers--;
        Firmware.watchers--;
    }

    RowLayout {
        width: parent.width
        spacing: 12

        Txt {
            text: !Power.hasBattery ? "AC" : root.scrubbing ? `At ${root.shownPercent}%` : `${Power.percent}%`
            font.pixelSize: Theme.fontHeadline
            font.weight: Font.DemiBold
            color: root.scrubbing ? Theme.accentInk : Power.hasBattery && Power.percent < 20 ? Theme.error : Theme.text
        }

        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            wrapMode: Text.Wrap
            text: root.scrubbing ? Power.forecastFor(root.scrubTarget) : Power.statusText
            color: Theme.textMuted
        }
    }

    Item {
        visible: Power.hasBattery
        width: parent.width
        height: 20

        Row {
            id: blocks
            anchors { fill: parent; topMargin: 4; bottomMargin: 4 }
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
                    scale: hovered ? 1.07 : 1

                    Rectangle {
                        anchors.fill: parent
                        radius: Math.min(4, Theme.radiusSmall)
                        color: block.targeted ? Qt.tint(Theme.surfaceHigh, Qt.alpha(root.gaugeColor(root.shownPercent), 0.38)) : Theme.surfaceHigh
                        antialiasing: true
                    }

                    Rectangle {
                        visible: block.fillFraction > 0
                        width: parent.width * block.fillFraction
                        height: parent.height
                        radius: Math.min(4, Theme.radiusSmall)
                        color: root.gaugeColor(Power.percent)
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
        options: Power.modes
        currentKey: Power.powerMode
        onSelected: key => Power.setPowerMode(key)
    }
}
