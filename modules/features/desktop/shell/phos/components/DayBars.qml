pragma ComponentBehavior: Bound

import QtQuick
import qs.theme

Item {
    id: root

    property var days: []
    property int hovered: -1
    property bool labelled: true

    readonly property bool crisp: Theme.borderWidth > 1
    readonly property color fill: crisp ? Theme.accent : Theme.accentInk
    readonly property real peak: days.reduce((highest, day) => Math.max(highest, day.seconds), 1)
    readonly property int labelHeight: labelled ? 16 : 0

    implicitHeight: 72

    Row {
        id: bars
        anchors { fill: parent; leftMargin: 4; rightMargin: 4 }
        spacing: 6

        Repeater {
            model: root.days.length

            Item {
                id: bar

                required property int index
                readonly property var day: root.days[index] ?? ({ label: "", seconds: 0 })
                readonly property bool latest: index === root.days.length - 1

                width: (bars.width - (root.days.length - 1) * bars.spacing) / root.days.length
                height: bars.height

                Rectangle {
                    anchors { bottom: parent.bottom; bottomMargin: root.labelHeight }
                    width: parent.width
                    height: Math.max(3, (parent.height - root.labelHeight) * bar.day.seconds / root.peak)
                    radius: Math.min(4, Theme.radiusSmall)
                    color: bar.latest || bar.index === root.hovered ? root.fill : Qt.tint(Theme.surfaceHigh, Qt.alpha(root.fill, 0.38))
                    border.width: root.crisp ? Theme.borderWidth : 0
                    border.color: Theme.frame
                    antialiasing: true

                    Behavior on height { NumberAnimation { duration: Theme.durationSlow; easing.type: Easing.OutCubic } }
                }

                Txt {
                    visible: root.labelled
                    anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
                    text: bar.day.label
                    color: bar.latest ? Theme.text : Theme.textFaint
                    font.pixelSize: 10
                    font.weight: bar.latest ? Font.ExtraBold : Font.DemiBold
                }
            }
        }
    }

    MouseArea {
        anchors.fill: bars
        hoverEnabled: true
        onPositionChanged: mouse => root.hovered = Math.max(0, Math.min(root.days.length - 1, Math.floor(mouse.x / width * root.days.length)))
        onExited: root.hovered = -1
    }
}
