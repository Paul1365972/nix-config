pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme
import qs.components

Item {
    id: root

    required property ShellScreen screen

    readonly property bool numbered: Theme.rice.numberedWorkspaces
    readonly property int activeId: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? 1
    readonly property var occupied: Hyprland.workspaces.values
        .filter(workspace => workspace.id > 0 && workspace.toplevels.values.length > 0)
        .map(workspace => workspace.id)
    readonly property int count: Math.max(5, activeId, ...occupied)

    implicitWidth: row.implicitWidth
    implicitHeight: 26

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

                width: root.numbered ? 26 : active ? 36 : 18
                height: 22
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${workspaceId} })`)

                Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }

                Rectangle {
                    anchors.centerIn: parent
                    width: root.numbered ? 22 : slot.active ? 26 : 8
                    height: root.numbered ? 20 : slot.active ? 10 : 8
                    radius: Theme.radiusFull
                    color: slot.active ? Theme.accent : slot.busy && !root.numbered ? Theme.textMuted : "transparent"
                    border.width: root.numbered || slot.active || slot.busy ? 0 : 1.5
                    border.color: Theme.textFaint

                    Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutBack; easing.overshoot: 1.6 } }
                    Behavior on color { ColorAnimation { duration: Theme.duration } }
                }

                Txt {
                    anchors.centerIn: parent
                    visible: root.numbered
                    text: slot.workspaceId
                    font.pixelSize: Theme.fontSmall + 1
                    color: slot.active ? Theme.accentText : slot.busy ? Theme.text : Theme.textFaint
                }
            }
        }
    }

    WheelHandler {
        onWheel: event => Hyprland.dispatch(`hl.dsp.focus({ workspace = "${event.angleDelta.y > 0 ? "e-1" : "e+1"}" })`)
    }
}
