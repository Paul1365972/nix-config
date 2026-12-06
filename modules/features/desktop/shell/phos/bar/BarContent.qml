pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.theme
import qs.components

Item {
    id: root

    required property ShellScreen screen
    required property var barWindow
    property var registerAnchor: null
    property bool preview: false

    readonly property string shellKind: Theme.rice.barShell ?? "islands"
    readonly property bool isConsole: shellKind === "console"
    readonly property bool isFlat: shellKind === "flat"
    readonly property bool isPills: shellKind === "pills"
    readonly property bool isIslands: shellKind === "islands"
    readonly property var zones: Theme.rice.zones ?? ({ start: [], before: [], center: [], after: [], end: [] })

    readonly property real consoleWidth: Math.round(Math.max(760, Math.min(980, width * 0.62)))
    readonly property real stageX: isConsole ? Math.round((width - consoleWidth) / 2) : (Theme.barFloating ? 8 : 0)
    readonly property real stageW: isConsole ? consoleWidth : (width - (Theme.barFloating ? 16 : 0))
    readonly property real padX: isConsole ? 12 : (isFlat ? 10 : 0)

    implicitHeight: Theme.barHeight

    Box {
        visible: root.isFlat
        anchors.fill: parent
        radius: 0
        color: Theme.barSurface

        Rectangle {
            anchors { left: parent.left; right: parent.right }
            y: Theme.barBottom ? 0 : parent.height - 1
            height: 1
            color: Theme.barFrame
        }
    }

    Item {
        id: stage
        x: root.stageX
        y: 0
        width: root.stageW
        height: root.height

        Box {
            visible: root.isConsole
            anchors.fill: parent
            radius: Theme.radiusFull
            color: Theme.barSurface
            border.width: Theme.borderWidth
            border.color: Theme.barFrame

            Rectangle {
                visible: Theme.surfaceGlow
                anchors {
                    left: parent.left; right: parent.right; top: parent.top
                    leftMargin: Math.max(10, parent.height / 2)
                    rightMargin: Math.max(10, parent.height / 2)
                    topMargin: 1
                }
                height: 1
                color: Qt.alpha("#ffffff", 0.14)
            }
        }

        IslandWrap {
            visible: root.isIslands
            targetItem: startZone
        }

        IslandWrap {
            visible: root.isIslands
            targetItem: centerZone
        }

        IslandWrap {
            visible: root.isIslands
            targetItem: endZone
        }

        BarZone {
            id: centerZone
            anchors.centerIn: parent
            screen: root.screen
            barWindow: root.barWindow
            moduleIds: root.zones.center
            registerAnchor: root.registerAnchor
            preview: root.preview
        }

        BarZone {
            id: beforeZone
            anchors {
                right: centerZone.left
                rightMargin: root.isIslands ? 18 : 10
                verticalCenter: parent.verticalCenter
            }
            screen: root.screen
            barWindow: root.barWindow
            moduleIds: root.zones.before
            registerAnchor: root.registerAnchor
            preview: root.preview
            maxVolatileWidth: Math.max(80, (stage.width - centerZone.width) / 2 - startZone.width - 28)
        }

        BarZone {
            id: afterZone
            anchors {
                left: centerZone.right
                leftMargin: root.isIslands ? 18 : 10
                verticalCenter: parent.verticalCenter
            }
            screen: root.screen
            barWindow: root.barWindow
            moduleIds: root.zones.after
            registerAnchor: root.registerAnchor
            preview: root.preview
            maxVolatileWidth: Math.max(80, (stage.width - centerZone.width) / 2 - endZone.width - 28)
        }

        BarZone {
            id: startZone
            anchors {
                left: parent.left
                leftMargin: root.isIslands ? 10 : root.padX
                verticalCenter: parent.verticalCenter
            }
            screen: root.screen
            barWindow: root.barWindow
            moduleIds: root.zones.start
            registerAnchor: root.registerAnchor
            preview: root.preview
            maxVolatileWidth: Math.max(0, Math.min(root.isConsole ? 150 : stage.width * 0.22, beforeZone.x - x - rigidWidth - 12))
        }

        BarZone {
            id: endZone
            anchors {
                right: parent.right
                rightMargin: root.isIslands ? 10 : root.padX
                verticalCenter: parent.verticalCenter
            }
            screen: root.screen
            barWindow: root.barWindow
            moduleIds: root.zones.end
            registerAnchor: root.registerAnchor
            preview: root.preview
            reverse: true
            maxVolatileWidth: Math.max(0, Math.min(root.isConsole ? 140 : 180, stage.width - (root.isIslands ? 10 : root.padX) - afterZone.x - afterZone.width - rigidWidth - 12))
        }
    }

    component IslandWrap: Item {
        required property Item targetItem

        x: targetItem.x - 10
        y: 0
        width: targetItem.width + 20
        height: root.height

        Rectangle {
            visible: Theme.hardShadow > 0
            x: Theme.hardShadow
            y: Theme.hardShadow
            width: parent.width
            height: parent.height
            radius: Theme.radiusFull
            color: Theme.shadowColor
        }

        Box {
            anchors.fill: parent
            radius: Theme.radiusFull
            color: Theme.barSurface
            border.width: Theme.borderWidth
            border.color: Theme.barFrame
        }
    }
}
