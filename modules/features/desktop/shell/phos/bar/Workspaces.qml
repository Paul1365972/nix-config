pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.theme
import qs.components

Item {
    id: root

    required property ShellScreen screen
    required property string face
    required property int minimum
    required property int iconLimit
    property bool interactive: true

    readonly property bool dotted: face === "dots"
    readonly property bool pictured: face === "icons"
    readonly property int activeId: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? 1
    readonly property string appsJson: {
        const apps = {};
        for (const workspace of Hyprland.workspaces.values) {
            if (workspace.id > 0 && workspace.toplevels.values.length > 0)
                apps[workspace.id] = [...new Set(workspace.toplevels.values.map(toplevel => toplevel.wayland?.appId ?? ""))];
        }
        return JSON.stringify(apps);
    }
    readonly property var apps: JSON.parse(appsJson)
    readonly property int count: Math.max(minimum, activeId, ...Object.keys(apps).map(Number))
    readonly property int activeIndex: Math.max(0, Math.min(count - 1, activeId - 1))
    readonly property var widths: Array.from({ length: count }, (unused, index) => slotWidth(shownApps(index + 1).length))
    readonly property int activeX: widths.slice(0, activeIndex).reduce((total, width) => total + width, 0)
    readonly property int pillInset: dotted ? 1 : 2

    function shownApps(workspaceId: int): var {
        return (apps[workspaceId] ?? []).slice(0, iconLimit);
    }

    function slotWidth(iconCount: int): int {
        if (dotted)
            return 20;
        return pictured && iconCount > 0 ? iconCount * 18 + 10 : 24;
    }

    implicitWidth: widths.reduce((total, width) => total + width, 0)
    implicitHeight: 24

    Rectangle {
        x: root.activeX + root.pillInset
        anchors.verticalCenter: parent.verticalCenter
        width: root.widths[root.activeIndex] - root.pillInset * 2
        height: root.dotted ? 10 : 20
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
        Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Theme.durationColor } }
    }

    Row {
        Repeater {
            model: root.count

            MouseArea {
                id: slot

                required property int index
                readonly property int workspaceId: index + 1
                readonly property bool active: workspaceId === root.activeId
                readonly property bool busy: root.apps[workspaceId] !== undefined
                readonly property bool pictured: root.pictured && busy

                width: root.widths[index]
                height: root.height
                enabled: root.interactive
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${workspaceId} })`)

                Rectangle {
                    anchors.centerIn: parent
                    visible: root.dotted && !slot.active
                    width: 7
                    height: 7
                    radius: Theme.radiusFull
                    color: slot.busy ? Theme.barMuted : "transparent"
                    border.width: slot.busy ? 0 : 1.5
                    border.color: Qt.alpha(Theme.barText, 0.42)
                }

                Txt {
                    anchors.centerIn: parent
                    visible: !root.dotted && !slot.pictured
                    text: slot.workspaceId
                    font.pixelSize: Theme.fontSmall
                    font.weight: slot.active ? Font.Bold : Font.Medium
                    color: slot.active ? Theme.accentText : slot.busy ? Theme.barText : Qt.alpha(Theme.barText, 0.45)
                }

                Rectangle {
                    anchors { fill: parent; leftMargin: 2; rightMargin: 2; topMargin: 2; bottomMargin: 2 }
                    visible: slot.pictured && !slot.active
                    radius: Theme.radiusFull
                    color: Qt.alpha(Theme.barText, 0.1)
                }

                Row {
                    anchors.centerIn: parent
                    visible: slot.pictured
                    spacing: 2

                    Repeater {
                        model: slot.pictured ? root.shownApps(slot.workspaceId) : []

                        IconImage {
                            required property string modelData

                            implicitSize: 16
                            source: Quickshell.iconPath((modelData ? DesktopEntries.heuristicLookup(modelData)?.icon : "") || modelData, "application-x-executable")
                            asynchronous: true
                        }
                    }
                }
            }
        }
    }

    WheelHandler {
        enabled: root.interactive
        onWheel: event => Hyprland.dispatch(`hl.dsp.focus({ workspace = "${event.angleDelta.y > 0 ? "e-1" : "e+1"}" })`)
    }
}
