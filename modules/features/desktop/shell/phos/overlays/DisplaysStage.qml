pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.components
import "../services/DisplayMath.js" as DisplayMath
import "../services/DisplayLayouts.js" as DisplayLayouts

Box {
    id: root

    required property var monitors
    required property var outputs
    required property string selectedName

    readonly property var placed: DisplayLayouts.canvases(outputs)
    readonly property var reach: DisplayMath.bounds(placed.map(DisplayMath.rect))
    readonly property real zoom: Math.min(width * 0.7 / reach.width, height * 0.56 / reach.height)
    readonly property real originX: (width - reach.width * zoom) / 2 - reach.x * zoom
    readonly property real originY: (height - reach.height * zoom) / 2 - reach.y * zoom
    readonly property real pull: 28 / zoom

    property bool dragging: false

    signal selected(string name)
    signal dropped(string name, real x, real y)

    color: Theme.surface
    border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 1
    border.color: Theme.borderWidth > 1 ? Theme.frame : Theme.outline
    z: dragging ? 1 : 0

    Repeater {
        model: root.placed

        Item {
            id: tile

            required property var modelData
            required property int index

            readonly property var monitor: root.monitors.find(candidate => candidate.name === modelData.name)
            readonly property var size: DisplayMath.logicalSize(modelData)
            readonly property bool current: root.selectedName === modelData.name
            readonly property bool dragging: shift.x !== 0 || shift.y !== 0
            readonly property real freeX: modelData.x + shift.x / root.zoom
            readonly property real freeY: modelData.y + shift.y / root.zoom
            readonly property var others: root.placed.filter(spec => spec.name !== modelData.name).map(DisplayMath.rect)
            readonly property var mirrors: root.outputs.filter(output => output.mirror === modelData.name).map(output => output.name)
            readonly property var landing: DisplayMath.settle({ x: freeX, y: freeY, width: size.width, height: size.height }, others, root.pull)

            property point shift: Qt.point(0, 0)

            x: root.originX + modelData.x * root.zoom + shift.x
            y: root.originY + modelData.y * root.zoom + shift.y
            z: grip.pressed ? 2 : current ? 1 : 0
            width: size.width * root.zoom
            height: size.height * root.zoom
            onDraggingChanged: root.dragging = dragging

            Behavior on x { enabled: !grip.pressed; NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
            Behavior on y { enabled: !grip.pressed; NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }

            TextMetrics {
                id: logicalSize
                text: `${tile.size.width} × ${tile.size.height}`
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSmall
            }

            Rectangle {
                visible: tile.dragging
                x: (tile.landing.x - tile.freeX) * root.zoom
                y: (tile.landing.y - tile.freeY) * root.zoom
                width: parent.width
                height: parent.height
                radius: Theme.radiusSmall
                color: Qt.alpha(Theme.accent, 0.14)
                border.width: 2
                border.color: Theme.accentInk
            }

            Box {
                anchors { fill: parent; margins: 2 }
                radius: Theme.radiusSmall
                color: tile.current ? Theme.accent : Theme.surfaceHigh
                border.width: Math.max(1, Theme.borderWidth)
                border.color: tile.current ? Theme.frame : Theme.outline
                opacity: tile.dragging ? 0.82 : 1

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 16
                    spacing: 2

                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: parent.parent.height > 96
                        name: tile.monitor?.builtIn ? "laptop_mac" : "desktop_windows"
                        size: 24
                        color: label.color
                    }

                    Txt {
                        id: label
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: tile.modelData.name
                        color: tile.current ? Theme.accentText : Theme.text
                        font.weight: Font.Bold
                    }

                    Txt {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        visible: parent.parent.height > 60 && logicalSize.advanceWidth <= width
                        text: logicalSize.text
                        color: tile.current ? Qt.alpha(Theme.accentText, 0.75) : Theme.textMuted
                        font.pixelSize: Theme.fontSmall
                    }

                    Txt {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        visible: tile.mirrors.length > 0 && parent.parent.height > 80
                        text: `Also on ${tile.mirrors.join(", ")}`
                        color: tile.current ? Qt.alpha(Theme.accentText, 0.75) : Theme.textMuted
                        font.pixelSize: Theme.fontSmall
                        font.weight: Font.DemiBold
                    }
                }
            }

            MouseArea {
                id: grip

                property point grabbed

                anchors.fill: parent
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                onPressed: mouse => {
                    grabbed = mapToItem(root, mouse.x, mouse.y);
                    root.selected(tile.modelData.name);
                }
                onPositionChanged: mouse => {
                    const now = mapToItem(root, mouse.x, mouse.y);
                    tile.shift = Qt.point(now.x - grabbed.x, now.y - grabbed.y);
                }
                onReleased: {
                    if (tile.dragging)
                        root.dropped(tile.modelData.name, tile.freeX, tile.freeY);
                    tile.shift = Qt.point(0, 0);
                }
                onCanceled: tile.shift = Qt.point(0, 0)
            }
        }
    }
}
