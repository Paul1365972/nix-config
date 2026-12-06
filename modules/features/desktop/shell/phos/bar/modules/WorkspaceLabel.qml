import QtQuick
import Quickshell.Hyprland
import qs.theme
import qs.components
import ".."

BarModule {
    id: root

    readonly property int wsId: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? 1

    interactive: false
    implicitWidth: Math.ceil(metrics.advanceWidth) + 20

    TextMetrics {
        id: metrics
        text: "Workspace 10"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.Bold
    }

    Txt {
        anchors.centerIn: parent
        text: `Workspace ${root.wsId}`
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.Bold
        color: Theme.barText
    }
}
