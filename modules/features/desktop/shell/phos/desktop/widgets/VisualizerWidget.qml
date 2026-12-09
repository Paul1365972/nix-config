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
    animated: !covered
    calm: UPower.onBattery || Shell.powerSaving
    sensitivity: sensitivities[host.options.sensitivity] ?? 1
    barCount: Number(host.options.bars) || 32
    hanging: (shownFace === "ribbons" || shownFace === "bars") && host.options.grows === "down"

    implicitHeight: Math.round(host.sceneHeight * (heights[host.options.height] ?? heights.regular))
    implicitWidth: shownFace === "ring"
        ? implicitHeight
        : Math.round((host.sceneWidth - 24) * ((shownFace === "ribbons" || shownFace === "bars" || shownFace === "wave") ? (spans[host.options.span] ?? 1) : 1))
}
