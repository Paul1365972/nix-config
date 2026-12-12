pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    readonly property var tones: ({ ok: "good", starting: "warning", down: "error" })
    readonly property int runningCount: Health.services.filter(service => service.state === "ok").length
    readonly property bool settled: Health.services.every(service => service.state !== "unknown" && service.state !== "starting")

    name: "health"
    cardWidth: 390

    Component.onCompleted: Health.watchers++
    Component.onDestruction: Health.watchers--

    Txt {
        width: parent.width
        text: Health.alerts.length > 0 ? Health.alerts.map(service => service.label + " " + service.detail.toLowerCase()).join(", ")
            : root.settled ? `${root.runningCount} service${root.runningCount === 1 ? "" : "s"} running` : "Checking services…"
        color: Health.alerts.length > 0 ? Theme.error : Theme.text
        font.pixelSize: Theme.fontTitle
        font.weight: Font.DemiBold
    }

    Column {
        width: parent.width
        spacing: 2

        Repeater {
            model: Health.services

            EntryRow {
                id: entry

                required property var modelData
                readonly property bool down: modelData.state === "down"
                readonly property bool alert: Health.alerts.some(service => service.id === modelData.id)

                width: parent.width
                icon: modelData.icon
                iconTint: alert ? Theme.error : Theme.text
                title: modelData.label
                detail: modelData.muted ? `${modelData.detail} · quiet until it recovers` : modelData.detail
                tone: down && !alert ? "idle" : root.tones[modelData.state] ?? "idle"

                IconButton {
                    visible: entry.down && !entry.modelData.quiet
                    implicitWidth: 30
                    implicitHeight: 30
                    icon: entry.modelData.muted ? "notifications_off" : "notifications"
                    iconSize: 17
                    iconColor: Theme.textMuted
                    onClicked: Health.setMuted(entry.modelData.id, !entry.modelData.muted)
                }

                Chip {
                    visible: entry.modelData.startable
                    implicitHeight: 30
                    icon: entry.down ? "play_arrow" : "restart_alt"
                    label: entry.down ? "Start" : "Restart"
                    highlighted: entry.alert
                    onClicked: entry.down ? Health.start(entry.modelData.id) : Health.restart(entry.modelData.id)
                }

                Chip {
                    visible: entry.modelData.launchCommand !== undefined
                    implicitHeight: 30
                    icon: "open_in_new"
                    label: "Open"
                    highlighted: entry.alert
                    onClicked: {
                        Health.launch(entry.modelData.id);
                        Shell.active = "";
                    }
                }
            }
        }
    }
}
