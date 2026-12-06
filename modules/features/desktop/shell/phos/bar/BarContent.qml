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

    readonly property bool isConsole: Theme.barShell === "console"
    readonly property bool isFlat: Theme.barShell === "flat"
    readonly property bool isIslands: Theme.barShell === "islands"
    readonly property var zones: Theme.look.bar.zones

    readonly property real consoleWidth: Math.round(Math.max(760, Math.min(980, width * 0.62)))
    readonly property real stageX: isConsole ? Math.round((width - consoleWidth) / 2) : (Theme.barFloating ? 8 : 0)
    readonly property real stageW: isConsole ? consoleWidth : (width - (Theme.barFloating ? 16 : 0))
    readonly property real edgePad: isIslands || isFlat ? 10 : isConsole ? 12 : 0
    readonly property real zoneGap: isIslands ? 28 : 10

    readonly property real elasticCap: isConsole ? 150 : stageW * 0.22
    readonly property real rigidWidth: startZone.rigidWidth + beforeZone.rigidWidth + centerZone.rigidWidth + afterZone.rigidWidth + endZone.rigidWidth
    readonly property int elasticCount: startZone.elasticCount + beforeZone.elasticCount + centerZone.elasticCount + afterZone.elasticCount + endZone.elasticCount
    readonly property real centerElastic: Math.max(0, Math.min(elasticCap, (stageW - edgePad * 2 - zoneGap * 4 - rigidWidth) / Math.max(1, elasticCount)))
    readonly property real centerReach: centerZone.rigidWidth + centerZone.elasticCount * centerElastic

    function sideElastic(edge: BarZone, inner: BarZone): real {
        const room = (stageW - centerReach) / 2 - edgePad - zoneGap * 2 - edge.rigidWidth - inner.rigidWidth;
        return Math.max(0, room / Math.max(1, edge.elasticCount + inner.elasticCount));
    }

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

        Island { zone: startZone }
        Island { zone: beforeZone }
        Island { zone: centerZone }
        Island { zone: afterZone }
        Island { zone: endZone }

        Zone {
            id: centerZone
            anchors.centerIn: parent
            moduleIds: root.zones.center
            elasticWidth: root.centerElastic
        }

        Zone {
            id: beforeZone
            anchors { right: centerZone.left; rightMargin: root.zoneGap; verticalCenter: parent.verticalCenter }
            moduleIds: root.zones.before
            elasticWidth: root.sideElastic(startZone, beforeZone)
        }

        Zone {
            id: afterZone
            anchors { left: centerZone.right; leftMargin: root.zoneGap; verticalCenter: parent.verticalCenter }
            moduleIds: root.zones.after
            elasticWidth: root.sideElastic(endZone, afterZone)
        }

        Zone {
            id: startZone
            anchors { left: parent.left; leftMargin: root.edgePad; verticalCenter: parent.verticalCenter }
            moduleIds: root.zones.start
            elasticWidth: Math.min(root.elasticCap, root.sideElastic(startZone, beforeZone))
        }

        Zone {
            id: endZone
            anchors { right: parent.right; rightMargin: root.edgePad; verticalCenter: parent.verticalCenter }
            moduleIds: root.zones.end
            elasticWidth: Math.min(root.elasticCap, root.sideElastic(endZone, afterZone))
        }
    }

    component Zone: BarZone {
        screen: root.screen
        barWindow: root.barWindow
        registerAnchor: root.registerAnchor
        preview: root.preview
    }

    component Island: Item {
        required property BarZone zone

        visible: root.isIslands && zone.width > 0
        x: zone.x - 10
        width: zone.width + 20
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
