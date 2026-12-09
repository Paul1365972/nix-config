pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components
import "Fit.js" as Fit

Item {
    id: root

    required property ShellScreen screen
    required property var barWindow
    property bool preview: false

    readonly property bool isConsole: Theme.barShell === "console"
    readonly property bool isFlat: Theme.barShell === "flat"
    readonly property bool isIslands: Theme.barShell === "islands"
    readonly property var zones: Theme.look.bar.zones

    readonly property real consoleWidth: Math.round(Math.max(760, Math.min(1120, width * 0.7)))
    readonly property real stageX: isConsole ? Math.round((width - consoleWidth) / 2) : (Theme.barFloating ? 8 : 0)
    readonly property real stageW: isConsole ? consoleWidth : (width - (Theme.barFloating ? 16 : 0))
    readonly property real edgePad: isIslands || isFlat ? 10 : isConsole ? 12 : 0
    readonly property real zoneGap: isIslands ? 28 : 10

    readonly property real elasticCap: isConsole ? 150 : stageW * 0.22
    readonly property real sideInset: edgePad + zoneGap * 2
    readonly property real chevronWidth: startZone.chevronWidth
    readonly property real sideBudget: (stageW - centerZone.rigidWidth) / 2 - sideInset

    readonly property var centerDropped: Fit.dropped(centerZone.candidates.slice().reverse(), stageW - (sideInset + chevronWidth) * 2, 0)
    readonly property var leftDropped: Fit.dropped(beforeZone.candidates.concat(startZone.candidates.slice().reverse()), sideBudget, chevronWidth)
    readonly property var rightDropped: Fit.dropped(afterZone.candidates.slice().reverse().concat(endZone.candidates), sideBudget, chevronWidth)
    readonly property string dropped: leftDropped.concat(centerDropped, rightDropped).join(",")
    readonly property var absences: Object.assign({}, startZone.absences, beforeZone.absences, centerZone.absences, afterZone.absences, endZone.absences)

    readonly property real sideSlack: sideBudget - Math.max(startZone.rigidWidth + beforeZone.rigidWidth, afterZone.rigidWidth + endZone.rigidWidth)
    readonly property real centerElastic: Math.max(0, Math.min(elasticCap, sideSlack * 2 / Math.max(1, centerZone.elasticCount)))
    readonly property real centerReach: centerZone.rigidWidth + centerZone.elasticCount * centerElastic

    function sideElastic(edge: BarZone, inner: BarZone): real {
        const room = (stageW - centerReach) / 2 - sideInset - edge.rigidWidth - inner.rigidWidth;
        return Math.max(0, room / Math.max(1, edge.elasticCount + inner.elasticCount));
    }

    function publish(modules: var): void {
        if (preview)
            Edit.overflow = modules;
        else
            Bars.setOverflow(screen, modules);
    }

    onDroppedChanged: publish(dropped === "" ? [] : dropped.split(","))
    Component.onDestruction: publish([])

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
            dropped: root.centerDropped
        }

        Zone {
            id: beforeZone
            anchors { right: centerZone.left; rightMargin: root.zoneGap; verticalCenter: parent.verticalCenter }
            moduleIds: root.zones.before
            elasticWidth: root.sideElastic(startZone, beforeZone)
            dropped: root.leftDropped
        }

        Zone {
            id: afterZone
            anchors { left: centerZone.right; leftMargin: root.zoneGap; verticalCenter: parent.verticalCenter }
            moduleIds: root.zones.after
            elasticWidth: root.sideElastic(endZone, afterZone)
            dropped: root.rightDropped
        }

        Zone {
            id: startZone
            anchors { left: parent.left; leftMargin: root.edgePad; verticalCenter: parent.verticalCenter }
            moduleIds: root.zones.start
            elasticWidth: Math.min(root.elasticCap, root.sideElastic(startZone, beforeZone))
            dropped: root.leftDropped
            chevron: root.leftDropped.length > 0 ? "trailing" : ""
        }

        Zone {
            id: endZone
            anchors { right: parent.right; rightMargin: root.edgePad; verticalCenter: parent.verticalCenter }
            moduleIds: root.zones.end
            elasticWidth: Math.min(root.elasticCap, root.sideElastic(endZone, afterZone))
            dropped: root.rightDropped
            chevron: root.rightDropped.length + root.centerDropped.length > 0 ? "leading" : ""
        }
    }

    component Zone: BarZone {
        screen: root.screen
        barWindow: root.barWindow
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
            x: Theme.shadowDx
            y: Theme.shadowDy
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
