pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    property real sceneScale: 1

    readonly property real unit: 1 / Math.max(0.1, sceneScale)
    readonly property real thickness: Math.max(1, Math.round(2 * unit))

    function tintFor(label: string): color {
        if (label.startsWith("="))
            return Theme.warning;
        if (label === "FLUSH")
            return Theme.secondary;
        return Theme.accent;
    }

    Repeater {
        model: Edit.guides

        Item {
            id: guide

            required property var modelData
            readonly property bool vertical: modelData.orientation === "v"
            readonly property string label: modelData.label ?? ""
            readonly property real span: Math.max(0, modelData.end - modelData.start)
            readonly property color tint: root.tintFor(label)
            readonly property color ink: tint.r * 0.299 + tint.g * 0.587 + tint.b * 0.114 > 0.55 ? "#161616" : "#ffffff"

            x: vertical ? Math.round(modelData.pos - root.thickness / 2) : modelData.start
            y: vertical ? modelData.start : Math.round(modelData.pos - root.thickness / 2)
            width: vertical ? root.thickness : span
            height: vertical ? span : root.thickness

            Rectangle {
                anchors.fill: parent
                color: guide.tint
            }

            Repeater {
                model: 2

                Rectangle {
                    required property int index
                    readonly property real reach: Math.round(9 * root.unit)

                    x: guide.vertical ? (guide.width - reach) / 2 : (index === 0 ? 0 : guide.width - root.thickness)
                    y: guide.vertical ? (index === 0 ? 0 : guide.height - root.thickness) : (guide.height - reach) / 2
                    width: guide.vertical ? reach : root.thickness
                    height: guide.vertical ? root.thickness : reach
                    color: guide.tint
                }
            }

            Rectangle {
                id: badge

                readonly property real reachX: width * root.unit / 2 + 6
                readonly property real reachY: height * root.unit / 2 + 6
                readonly property real centerX: guide.vertical ? guide.x + guide.width / 2 : guide.x + guide.span * 0.62
                readonly property real centerY: guide.vertical ? guide.y + guide.span * 0.38 : guide.y + guide.height / 2

                visible: guide.label !== ""
                x: Math.max(reachX, Math.min(root.width - reachX, centerX)) - guide.x - width / 2
                y: Math.max(reachY, Math.min(root.height - reachY, centerY)) - guide.y - height / 2
                width: badgeLabel.implicitWidth + 16
                height: 20
                scale: root.unit
                radius: Theme.rice.pills ? height / 2 : Theme.radiusSmall
                color: guide.tint
                border.width: Theme.borderWidth > 1 ? 1.5 : 0
                border.color: guide.ink

                Txt {
                    id: badgeLabel
                    anchors.centerIn: parent
                    text: guide.label
                    color: guide.ink
                    font.pixelSize: 10
                    font.weight: Font.ExtraBold
                    font.letterSpacing: 0.9
                }
            }
        }
    }
}
