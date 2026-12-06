import QtQuick
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    readonly property real fixedWidth: Math.ceil(metrics.advanceWidth)

    clickable: false
    implicitWidth: fixedWidth + (pillFrame ? 24 : 12)

    Component.onCompleted: SystemMetrics.readers++
    Component.onDestruction: SystemMetrics.readers--

    TextMetrics {
        id: metrics
        text: "CPU 100% · RAM 100%"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall
    }

    Txt {
        anchors.centerIn: parent
        width: root.fixedWidth
        horizontalAlignment: Text.AlignHCenter
        text: `CPU ${SystemMetrics.cpuPercent}% · RAM ${SystemMetrics.memoryPercent}%`
        font.pixelSize: Theme.fontSmall
        color: Theme.barMuted
    }
}
