pragma ComponentBehavior: Bound

import QtQuick
import qs.theme

Item {
    id: root

    property alias text: fill.text
    property alias font: fill.font
    property real strokeWidth: 2
    property color strokeColor: Theme.frame
    property color fillColor: Theme.text

    readonly property int strokeCopies: 12

    implicitWidth: fill.implicitWidth + strokeWidth * 2
    implicitHeight: fill.implicitHeight + strokeWidth * 2

    Repeater {
        model: root.strokeWidth > 0 ? root.strokeCopies : 0

        Text {
            required property int index

            x: root.strokeWidth * (1 + Math.cos(index * 2 * Math.PI / root.strokeCopies))
            y: root.strokeWidth * (1 + Math.sin(index * 2 * Math.PI / root.strokeCopies))
            text: fill.text
            textFormat: Text.PlainText
            font: fill.font
            color: root.strokeColor
        }
    }

    Text {
        id: fill

        x: root.strokeWidth
        y: root.strokeWidth
        textFormat: Text.PlainText
        color: root.fillColor
        font.family: Theme.displayFamily
        font.pixelSize: Theme.fontHeadline
        font.weight: Font.ExtraBold

        Behavior on color { ColorAnimation { duration: Theme.durationColor; easing.type: Easing.OutCubic } }
    }
}
