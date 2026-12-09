import QtQuick
import Quickshell.Hyprland
import qs.theme
import qs.components
import ".."

BarModule {
    id: root

    readonly property int workspaceId: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? 1

    clickable: false
    implicitWidth: label.implicitWidth + padding * 2

    Readout {
        id: label
        anchors.centerIn: parent
        text: `Workspace ${root.workspaceId}`
        template: "Workspace 00"
        color: Theme.barText
    }
}
