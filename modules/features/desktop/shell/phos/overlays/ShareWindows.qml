pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.theme
import qs.components

GridView {
    id: root

    required property var windows
    required property string chosen

    readonly property int columns: width >= 720 ? 4 : 3

    signal picked(string id)
    signal confirmed(string id)

    clip: true
    boundsBehavior: Flickable.StopAtBounds
    cellWidth: Math.floor(width / columns)
    cellHeight: Math.round(cellWidth * 0.62) + 36
    model: windows

    delegate: Item {
        id: cell

        required property var modelData

        readonly property HyprlandToplevel toplevel: Hyprland.toplevels.values.find(candidate => parseInt(candidate.address, 16) === modelData.address) ?? null
        readonly property bool current: root.chosen === modelData.id

        width: root.cellWidth
        height: root.cellHeight

        Box {
            anchors { fill: parent; margins: 5 }
            radius: Theme.radius
            color: cell.current ? Qt.alpha(Theme.accent, 0.18) : grip.containsMouse ? Theme.hover : "transparent"
            border.width: cell.current ? 2 : 0
            border.color: Theme.accentInk

            Item {
                id: stage
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
                height: parent.height - 44

                ScreencopyView {
                    id: preview

                    readonly property real fit: hasContent ? Math.min(stage.width / sourceSize.width, stage.height / sourceSize.height) : 0

                    anchors.centerIn: parent
                    width: sourceSize.width * fit
                    height: sourceSize.height * fit
                    captureSource: cell.toplevel?.wayland ?? null
                    live: true
                    visible: hasContent
                }

                Box {
                    anchors.fill: parent
                    visible: !preview.hasContent
                    radius: Theme.radiusSmall
                    color: Theme.surfaceHigh

                    AppIcon {
                        anchors.centerIn: parent
                        size: 40
                        application: cell.modelData.application
                    }
                }
            }

            Row {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 10 }
                height: 20
                spacing: 7

                AppIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 16
                    application: cell.modelData.application
                }

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 23
                    text: cell.modelData.title || cell.modelData.application
                    color: cell.current ? Theme.text : Theme.textMuted
                    font.pixelSize: Theme.fontSmall + 1
                    font.weight: cell.current ? Font.DemiBold : Font.Normal
                }
            }
        }

        MouseArea {
            id: grip
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked(cell.modelData.id)
            onDoubleClicked: root.confirmed(cell.modelData.id)
        }
    }
}
