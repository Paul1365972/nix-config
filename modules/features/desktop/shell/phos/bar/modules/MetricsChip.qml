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
    readonly property real fixedWidth: Math.ceil(metrics.advanceWidth)

    clickable: false
    implicitWidth: fixedWidth + (pillFrame ? 24 : 12)

    Component.onCompleted: SystemMetrics.readers++
    Component.onDestruction: SystemMetrics.readers--

    TextMetrics {
        id: metrics
        text: root.readings.map(reading => `${reading.label} 100%`).join(" · ")
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall
    }

    Txt {
        anchors.centerIn: parent
        width: root.fixedWidth
        horizontalAlignment: Text.AlignHCenter
        text: root.readings.map(reading => `${reading.label} ${reading.percent}%`).join(" · ")
        font.pixelSize: Theme.fontSmall
        color: Theme.barMuted
    }
}
