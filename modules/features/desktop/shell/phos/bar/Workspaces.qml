pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme
import qs.components

Box {
    id: root

    required property ShellScreen screen

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property int activeId: monitor?.activeWorkspace?.id ?? 1
    readonly property var occupied: Hyprland.workspaces.values.filter(workspace => workspace.id > 0 && workspace.toplevels.values.length > 0).map(workspace => workspace.id)
    readonly property int count: Math.max(5, activeId, ...occupied)

    implicitWidth: row.implicitWidth + 12
    implicitHeight: 26
    radius: height / 2
    color: Qt.alpha(Theme.surfaceHigh, 0.7)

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

                width: active ? 36 : 18
                height: 22
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${workspaceId} })`)

                Behavior on width {
                    NumberAnimation {
                        duration: Theme.duration
                        easing.type: Easing.OutCubic
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: slot.active ? 26 : 8
                    height: slot.active ? 10 : 8
                    radius: height / 2
                    color: slot.active ? Theme.accent : slot.busy ? Theme.textMuted : "transparent"
                    border.width: slot.active || slot.busy ? 0 : 1.5
                    border.color: Theme.textFaint

                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.duration
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.6
                        }
                    }
                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.duration
                        }
                    }
                }
            }
        }
    }

    WheelHandler {
        onWheel: event => Hyprland.dispatch(`hl.dsp.focus({ workspace = "${event.angleDelta.y > 0 ? "e-1" : "e+1"}" })`)
    }
}
