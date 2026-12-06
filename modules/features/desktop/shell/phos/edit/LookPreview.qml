pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import qs.theme
import qs.components
import "../bar/Modules.js" as Modules

ClippingRectangle {
    id: root

    required property var parts
    required property real sceneWidth

    readonly property var look: Theme.resolved(parts)
    readonly property real unit: width / sceneWidth
    readonly property string shell: look.bar.shell
    readonly property bool barBottom: look.bar.edge === "bottom"
    readonly property real barInset: shell === "flat" ? 0 : 4
    readonly property real barHeight: Math.max(10, Math.round(look.barHeight * unit * 2.4))
    readonly property real barReach: barInset + barHeight
    readonly property real stageWidth: shell === "console" ? Math.round(width * 0.66) : width - barInset * 2
    readonly property real cellHeight: shell === "pills" ? barHeight : Math.max(3, Math.round(barHeight * 0.34))
    readonly property real corner: look.pills ? 999 : Math.round(look.radius * 0.3)
    readonly property var shownWidgets: Object.values(parts.widgets).filter(placement => placement.visible)

    color: look.background

    Backdrop {
        anchors.fill: parent
        look: root.look
        pictured: root.parts.wallpaper !== ""
        allowOverlayEffects: false
    }

    Image {
        anchors.fill: parent
        visible: root.parts.wallpaper !== ""
        source: root.parts.wallpaper !== "" ? `file://${root.parts.wallpaper}` : ""
        sourceSize: Qt.size(root.width * 2, root.height * 2)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Repeater {
        model: root.shownWidgets

        Rectangle {
            required property var modelData

            x: Math.round(modelData.x * root.unit)
            y: Math.round(modelData.y * root.unit)
            width: Math.round(modelData.width * root.unit)
            height: Math.round(modelData.height * root.unit)
            radius: Math.round(root.look.radius * 0.25)
            color: root.look.surface
            border.width: 1
            border.color: root.look.frame
        }
    }

    Item {
        x: Math.round(parent.width * 0.27)
        y: Math.round((parent.height - height) / 2 + (root.barBottom ? -1 : 1) * root.barReach / 2)
        width: Math.round(parent.width * 0.46)
        height: Math.round(parent.height * 0.46)

        Rectangle {
            visible: root.look.hardShadow > 0
            x: 2
            y: 2
            width: parent.width
            height: parent.height
            radius: window.radius
            color: root.look.shadowColor
        }

        Rectangle {
            id: window
            anchors.fill: parent
            radius: Math.round(root.look.rounding * 0.35)
            color: root.look.surface
            border.width: root.look.borderSize > 1 ? 2 : 1
            border.color: root.look.borderSize > 0 ? root.look.accent : root.look.outline

            Text {
                x: 7
                y: 4
                text: "Aa"
                color: root.look.text
                font.family: root.look.displayFont
                font.pixelSize: 15
                font.weight: root.look.displayWeight
            }

            Row {
                anchors { left: parent.left; bottom: parent.bottom; margins: 7 }
                spacing: 3

                Repeater {
                    model: [root.look.accent, root.look.secondary, root.look.warning, root.look.error]

                    Rectangle {
                        required property var modelData

                        width: 8
                        height: 8
                        radius: root.look.pills ? 4 : 1
                        color: modelData
                    }
                }
            }
        }
    }

    Rectangle {
        visible: root.look.dock
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - height - 3 - (root.barBottom ? root.barReach + 2 : 0)
        width: Math.round(parent.width * 0.26)
        height: Math.max(7, Math.round(50 * root.unit * 1.5))
        radius: height / 2
        color: root.look.barSurface
        border.width: 1
        border.color: root.look.barFrame
    }

    Item {
        id: bar
        x: Math.round((parent.width - width) / 2)
        y: root.barBottom ? parent.height - height - root.barInset : root.barInset
        width: root.stageWidth
        height: root.barHeight

        Rectangle {
            visible: root.shell === "console" || root.shell === "flat"
            anchors.fill: parent
            radius: root.shell === "console" ? root.corner : 0
            color: root.look.barSurface
            border.width: root.shell === "console" ? 1 : 0
            border.color: root.look.barFrame
        }

        Rectangle {
            visible: root.shell === "flat"
            y: root.barBottom ? 0 : parent.height - 1
            width: parent.width
            height: 1
            color: root.look.barFrame
        }

        Zone {
            id: centerZone
            anchors.centerIn: parent
            ids: root.look.bar.zones.center
        }

        Zone {
            anchors { right: centerZone.left; rightMargin: 4; verticalCenter: parent.verticalCenter }
            ids: root.look.bar.zones.before
        }

        Zone {
            anchors { left: centerZone.right; leftMargin: 4; verticalCenter: parent.verticalCenter }
            ids: root.look.bar.zones.after
        }

        Zone {
            anchors { left: parent.left; leftMargin: root.shell === "pills" ? 0 : 5; verticalCenter: parent.verticalCenter }
            ids: root.look.bar.zones.start
        }

        Zone {
            anchors { right: parent.right; rightMargin: root.shell === "pills" ? 0 : 5; verticalCenter: parent.verticalCenter }
            ids: root.look.bar.zones.end
        }
    }

    component Zone: Item {
        id: zone

        required property var ids

        visible: ids.length > 0
        width: cells.width
        height: root.barHeight

        Rectangle {
            visible: root.shell === "islands"
            x: -4
            width: parent.width + 8
            height: parent.height
            radius: root.corner
            color: root.look.barSurface
            border.width: 1
            border.color: root.look.barFrame
        }

        Row {
            id: cells
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Repeater {
                model: zone.ids

                Rectangle {
                    required property string modelData

                    width: Math.round(root.barHeight * (Modules.find(modelData).elastic ? 1.9 : 0.9))
                    height: root.cellHeight
                    radius: root.shell === "pills" ? root.corner : height / 2
                    color: root.shell === "pills" ? root.look.barSurface : Qt.alpha(root.look.barText, 0.62)
                    border.width: root.shell === "pills" ? 1 : 0
                    border.color: root.look.barFrame
                }
            }
        }
    }
}
