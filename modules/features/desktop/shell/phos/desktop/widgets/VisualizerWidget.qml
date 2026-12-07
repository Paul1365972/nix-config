import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.services
import ".."

Visualizer {
    id: root

    required property WidgetHost host

    readonly property var spans: ({ full: 1, half: 0.5, third: 0.34 })
    readonly property var heights: ({ slim: 0.14, regular: 0.22, tall: 0.32 })
    readonly property var sensitivities: ({ calm: 0.65, normal: 1, lively: 1.5 })
    readonly property bool covered: Occlusion.covered(QsWindow.window?.screen ?? null, Qt.rect(host.x, host.y, host.width, host.height))

    face: host.face
    sample: host.editMode
    animated: !covered && !UPower.onBattery
    sensitivity: sensitivities[host.options.sensitivity]
    barCount: Number(host.options.bars)
    hanging: host.options.grows === "down"

    implicitHeight: Math.round(host.sceneHeight * heights[host.options.height])
    implicitWidth: face === "ring" ? implicitHeight : Math.round((host.sceneWidth - 24) * spans[host.options.span])
}
