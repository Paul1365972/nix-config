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
    readonly property int failingCount: Health.failing.length
    readonly property bool settled: Health.services.every(service => service.state !== "unknown" && service.state !== "starting")

    name: "health"
    cardWidth: 390

    Component.onCompleted: Health.watchers++
    Component.onDestruction: Health.watchers--

    Plate {
        id: plate
        width: parent.width
        title: "Services"
        subtitle: `${Health.services.length} watched`

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            PlateFigure {
                plate: plate
                text: `${root.runningCount}/${Health.services.length}`
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Txt {
                    Layout.fillWidth: true
                    text: "running"
                    color: plate.ink
                    font.weight: Font.Bold
                }

                Txt {
                    Layout.fillWidth: true
                    text: root.failingCount > 0 ? Health.failing.map(service => service.label).join(", ") : root.settled ? "Nothing needs you" : "Still checking"
                    color: plate.inkMuted
                    font.pixelSize: Theme.fontSmall
                }
            }

            Stamp {
                Layout.rightMargin: 6
                text: root.failingCount > 0 ? `${root.failingCount} down` : root.settled ? "All good" : "Checking"
                fill: root.failingCount > 0 ? Theme.error : root.settled ? Theme.accent : Theme.warning
            }
        }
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

                width: parent.width
                icon: modelData.icon
                iconTint: down ? Theme.error : Theme.text
                title: modelData.label
                detail: modelData.muted ? `${modelData.detail} · quiet until it recovers` : modelData.detail
                tone: root.tones[modelData.state] ?? "idle"

                IconButton {
                    visible: entry.down
                    implicitWidth: 30
                    implicitHeight: 30
                    icon: entry.modelData.muted ? "notifications_off" : "notifications"
                    iconSize: 17
                    iconColor: Theme.textMuted
                    onClicked: Health.setMuted(entry.modelData.id, !entry.modelData.muted)
                }

                Chip {
                    visible: entry.modelData.startable && entry.modelData.state !== "absent"
                    implicitHeight: 30
                    icon: entry.down ? "play_arrow" : "restart_alt"
                    label: entry.down ? "Start" : "Restart"
                    highlighted: entry.down
                    onClicked: entry.down ? Health.start(entry.modelData.id) : Health.restart(entry.modelData.id)
                }

                Chip {
                    visible: entry.modelData.launchCommand !== undefined
                    implicitHeight: 30
                    icon: "open_in_new"
                    label: "Open"
                    highlighted: entry.down
                    onClicked: {
                        Health.launch(entry.modelData.id);
                        Shell.active = "";
                    }
                }
            }
        }
    }
}
