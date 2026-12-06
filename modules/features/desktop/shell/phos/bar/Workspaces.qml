pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme
import qs.components

Item {
    id: root

    required property ShellScreen screen
    property bool interactive: true

    readonly property bool numbered: Theme.look.numberedWorkspaces
    readonly property int activeId: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? 1
    readonly property var occupied: Hyprland.workspaces.values
        .filter(workspace => workspace.id > 0 && workspace.toplevels.values.length > 0)
        .map(workspace => workspace.id)
    readonly property int count: Math.max(5, activeId, ...occupied)
    readonly property int slotWidth: numbered ? 24 : 20
    readonly property int activeIndex: Math.max(0, Math.min(count - 1, activeId - 1))

    implicitWidth: count * slotWidth
    implicitHeight: 24

    Rectangle {
        id: activePill

        x: root.activeIndex * root.slotWidth + (root.numbered ? 2 : 1)
        anchors.verticalCenter: parent.verticalCenter
        width: root.numbered ? root.slotWidth - 4 : root.slotWidth - 2
        height: root.numbered ? 20 : 10
        radius: Theme.radiusFull
        color: Theme.accent
        border.width: Theme.look.comicChips ? 1.5 : 0
        border.color: Theme.frame

        Behavior on x {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Theme.look.motion === "spring" ? Easing.OutBack : Easing.OutCubic
                easing.overshoot: 1.2
            }
        }
        Behavior on color { ColorAnimation { duration: Theme.durationColor } }
    }

    Row {
        id: row
        anchors.centerIn: parent

        Repeater {
            model: root.count

            MouseArea {
                id: slot

                required property int index
                readonly property int workspaceId: index + 1
                readonly property bool active: workspaceId === root.activeId
                readonly property bool busy: root.occupied.includes(workspaceId)

                width: root.slotWidth
                height: 22
                enabled: root.interactive
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${workspaceId} })`)

                Rectangle {
                    anchors.centerIn: parent
                    visible: !root.numbered && !slot.active
                    width: 7
                    height: 7
                    radius: Theme.radiusFull
                    color: slot.busy ? Theme.barMuted : "transparent"
                    border.width: slot.busy ? 0 : 1.5
                    border.color: Qt.alpha(Theme.barText, 0.42)
                }

                Txt {
                    anchors.centerIn: parent
                    visible: root.numbered
                    text: slot.workspaceId
                    font.pixelSize: Theme.fontSmall
                    font.weight: slot.active ? Font.Bold : Font.Medium
                    color: slot.active ? Theme.accentText : slot.busy ? Theme.barText : Qt.alpha(Theme.barText, 0.45)
                }
            }
        }
    }

    WheelHandler {
        enabled: root.interactive
        onWheel: event => Hyprland.dispatch(`hl.dsp.focus({ workspace = "${event.angleDelta.y > 0 ? "e-1" : "e+1"}" })`)
    }
}
