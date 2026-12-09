import QtQuick
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    readonly property var readings: [
        { key: "cpu", label: "CPU", percent: SystemMetrics.cpuPercent },
        { key: "memory", label: "RAM", percent: SystemMetrics.memoryPercent }
    ].filter(reading => options.readings === "both" || options.readings === reading.key)

    clickable: false
    implicitWidth: readout.implicitWidth + padding * 2

    Component.onCompleted: SystemMetrics.readers++
    Component.onDestruction: SystemMetrics.readers--

    Readout {
        id: readout
        anchors.centerIn: parent
        text: root.readings.map(reading => `${reading.label} ${reading.percent}%`).join(" · ")
        template: root.readings.map(reading => `${reading.label} 100%`).join(" · ")
        color: Theme.barMuted
        font.pixelSize: Theme.fontSmall
        font.weight: Font.Normal
    }
}
