import QtQuick
import qs.theme
import qs.services
import ".."

ReadoutChip {
    readonly property var alerts: Health.alerts

    idle: alerts.length === 0
    idleReason: "Appears when a service is down"
    icon: alerts.length === 1 ? alerts[0].icon : slot.module.icon
    text: alerts.length === 1 ? alerts[0].label : `${alerts.length} down`
    tint: Theme.error

    Component.onCompleted: Health.readers++
    Component.onDestruction: Health.readers--
}
