import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    readonly property real fixedWidth: Math.ceil(metrics.advanceWidth)

    implicitWidth: fixedWidth + 12
    implicitHeight: 26

    Component.onCompleted: SystemMetrics.active = true
    Component.onDestruction: SystemMetrics.active = false

    TextMetrics {
        id: metrics
        text: "CPU 100% · RAM 100%"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall
    }

    Txt {
        anchors.centerIn: parent
        width: root.fixedWidth
        horizontalAlignment: Text.AlignCenter
        text: `CPU ${SystemMetrics.cpuPercent}% · RAM ${SystemMetrics.memoryPercent}%`
        font.pixelSize: Theme.fontSmall
        color: Theme.barMuted
    }
}
