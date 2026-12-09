pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import qs.theme
import qs.components

Item {
    id: root

    required property var outputs
    required property var windows
    required property string chosen

    readonly property real reachLeft: Math.min(...outputs.map(output => output.x))
    readonly property real reachTop: Math.min(...outputs.map(output => output.y))
    readonly property real reachWidth: Math.max(...outputs.map(output => output.x + output.width)) - reachLeft
    readonly property real reachHeight: Math.max(...outputs.map(output => output.y + output.height)) - reachTop
    readonly property real zoom: Math.min((width - 48) / reachWidth, (height - 48) / reachHeight)
    readonly property real originX: (width - reachWidth * zoom) / 2 - reachLeft * zoom
    readonly property real originY: (height - reachHeight * zoom) / 2 - reachTop * zoom

    signal picked(string name)
    signal confirmed(string name)

    Repeater {
        model: root.outputs

        Item {
            id: tile

            required property var modelData

            readonly property bool current: root.chosen === modelData.name
            readonly property int gap: 5

            x: root.originX + modelData.x * root.zoom + gap
            y: root.originY + modelData.y * root.zoom + gap
            width: modelData.width * root.zoom - gap * 2
            height: modelData.height * root.zoom - gap * 2

            ClippingRectangle {
                anchors.fill: parent
                radius: Theme.radiusSmall
                color: Theme.background

                ShareDesk {
                    anchors.fill: parent
                    output: tile.modelData
                    windows: root.windows
                }
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: tile.current ? -4 : 0
                radius: Theme.radiusSmall + (tile.current ? 4 : 0)
                color: "transparent"
                border.width: tile.current ? 3 : grip.containsMouse ? 2 : 1
                border.color: tile.current || grip.containsMouse ? Theme.accentInk : Theme.outline
            }

            Box {
                anchors { left: parent.left; bottom: parent.bottom; margins: 8 }
                width: name.implicitWidth + 20
                height: 26
                radius: Theme.radiusFull
                color: tile.current ? Theme.accent : Qt.alpha(Theme.background, 0.88)

                Txt {
                    id: name
                    anchors.centerIn: parent
                    text: `${tile.modelData.name}   ${tile.modelData.width} × ${tile.modelData.height}`
                    color: tile.current ? Theme.accentText : Theme.text
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.Bold
                }
            }

            MouseArea {
                id: grip
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(tile.modelData.name)
                onDoubleClicked: root.confirmed(tile.modelData.name)
            }
        }
    }
}
