pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    readonly property var front: Timers.soonest ?? Timers.timers[0] ?? null
    readonly property string frontId: front?.id ?? ""
    readonly property var others: Timers.entries.map(entry => `timer:${entry.id}`).filter(id => id !== `timer:${frontId}` && Activity.find(id))
    readonly property var presets: [5, 15, 25, 45]

    name: "timer"
    anchorItem: Bars.anchor("activity", screen)
    cardWidth: 360

    Component.onCompleted: Activity.readers++
    Component.onDestruction: Activity.readers--

    RowLayout {
        visible: root.front !== null
        width: parent.width
        spacing: 12

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Txt {
                Layout.fillWidth: true
                text: root.front?.label ?? ""
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
            }

            Txt {
                text: !root.front ? "" : root.front.paused ? "Paused" : `Ends at ${Qt.formatTime(new Date(root.front.endsAt), "HH:mm")}`
                font.pixelSize: Theme.fontSmall
                color: root.front?.paused ? Theme.warning : Theme.textMuted
            }
        }

        Txt {
            text: root.front?.remainingText ?? ""
            font.pixelSize: Theme.fontHeadline
            font.weight: Font.DemiBold
        }
    }

    RowLayout {
        visible: root.front !== null
        width: parent.width

        Chip {
            icon: root.front?.paused ? "play_arrow" : "pause"
            label: root.front?.paused ? "Resume" : "Pause"
            onClicked: Timers.toggle(root.frontId)
        }

        Item { Layout.fillWidth: true }

        Chip {
            icon: "close"
            label: "Cancel"
            onClicked: Timers.cancel(root.frontId)
        }
    }

    Column {
        visible: root.others.length > 0
        width: parent.width
        spacing: 4

        Repeater {
            model: root.others

            ActivityRow {
                required property string modelData

                width: parent.width
                activityId: modelData
            }
        }
    }

    SectionTag {
        width: parent.width
        text: "Countdown"
    }

    Flow {
        width: parent.width
        spacing: 6

        Repeater {
            model: root.presets

            Chip {
                required property int modelData

                label: `${modelData} min`
                onClicked: Timers.start(modelData * 60, "")
            }
        }
    }

    Field {
        width: parent.width
        implicitHeight: 38
        icon: "timer"
        placeholder: "12 pasta, 90s or 1h30m"
        onAccepted: entered => {
            if (Timers.startFrom(entered.trim().replace(/^(\d+)(?=\s|$)/, "$1m")) !== "")
                text = "";
        }
    }
}
