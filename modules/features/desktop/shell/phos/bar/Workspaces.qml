pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme
import qs.components

Item {
    id: root

    required property ShellScreen screen
    property bool vertical: false

    readonly property bool numbered: Theme.rice.numberedWorkspaces && !vertical
    readonly property int activeId: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? 1
    readonly property var occupied: Hyprland.workspaces.values
        .filter(workspace => workspace.id > 0 && workspace.toplevels.values.length > 0)
        .map(workspace => workspace.id)
    readonly property int count: Math.max(5, activeId, ...occupied)
    readonly property int slotSize: vertical ? 24 : (numbered ? 26 : 22)
    readonly property int activeIndex: Math.max(0, Math.min(count - 1, activeId - 1))

    implicitWidth: vertical ? 28 : count * slotSize
    implicitHeight: vertical ? count * slotSize : 26

    Rectangle {
        id: activePill

        x: root.vertical ? (parent.width - width) / 2 : root.activeIndex * root.slotSize + (root.numbered ? 2 : 0)
        y: root.vertical ? root.activeIndex * root.slotSize + 1 : (parent.height - height) / 2
        width: root.vertical ? 12 : (root.numbered ? root.slotSize - 4 : root.slotSize)
        height: root.vertical ? root.slotSize - 2 : (root.numbered ? 20 : 12)
        radius: Theme.radiusFull
        color: Theme.accent
        border.width: Theme.rice.key === "bruteon" ? 1.5 : 0
        border.color: Theme.frame

        Behavior on x {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Theme.rice.motion === "spring" ? Easing.OutBack : Easing.OutCubic
                easing.overshoot: 1.25
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Theme.rice.motion === "spring" ? Easing.OutBack : Easing.OutCubic
                easing.overshoot: 1.25
            }
        }
        Behavior on color { ColorAnimation { duration: Theme.durationColor } }
    }

    Flow {
        id: slots
        anchors.fill: parent
        flow: root.vertical ? Flow.TopToBottom : Flow.LeftToRight

        Repeater {
            model: root.count

            MouseArea {
                id: slot

                required property int index
                readonly property int workspaceId: index + 1
                readonly property bool active: workspaceId === root.activeId
                readonly property bool busy: root.occupied.includes(workspaceId)

                width: root.vertical ? root.implicitWidth : root.slotSize
                height: root.vertical ? root.slotSize : root.implicitHeight
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${workspaceId} })`)

                Rectangle {
                    anchors.centerIn: parent
                    visible: !root.numbered && !slot.active
                    width: 8
                    height: 8
                    radius: Theme.radiusFull
                    color: slot.busy ? Theme.barMuted : "transparent"
                    border.width: slot.busy ? 0 : 1.5
                    border.color: Qt.alpha(Theme.barText, 0.45)
                }

                Txt {
                    anchors.centerIn: parent
                    visible: root.numbered
                    text: slot.workspaceId
                    font.pixelSize: Theme.fontSmall + 1
                    font.weight: slot.active ? Font.Bold : Font.Medium
                    color: slot.active ? Theme.accentText : slot.busy ? Theme.barText : Qt.alpha(Theme.barText, 0.45)
                }
            }
        }
    }

    WheelHandler {
        onWheel: event => Hyprland.dispatch(`hl.dsp.focus({ workspace = "${event.angleDelta.y > 0 ? "e-1" : "e+1"}" })`)
    }
}
