pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "../services/Duration.js" as Duration

Popout {
    id: root

    readonly property var front: Timers.soonest ?? Timers.timers[0] ?? null
    readonly property string frontId: front?.id ?? ""
    readonly property var others: Timers.entries.map(entry => `timer:${entry.id}`).filter(id => id !== `timer:${frontId}` && Activity.find(id))
    readonly property var presets: [5, 15, 25, 45]
    readonly property bool docked: anchorItem?.lift !== undefined
    readonly property real dockedCenter: docked ? anchorItem.mapToItem(null, anchorItem.width / 2, 0).x + (screenWidth - anchorItem.window.width) / 2 : 0

    name: "timer"
    cardWidth: 360
    fromBottom: docked || Theme.barBottom
    extraGrabWindows: docked ? [anchorItem.window] : []
    margins.left: docked ? Math.round(Math.max(8, Math.min(screenWidth - cardWidth - shadowMargin - 8, dockedCenter - cardWidth / 2))) : clampedLeft
    margins.bottom: docked ? anchorItem.lift - shadowMargin + 2 : 0

    Component.onCompleted: Activity.readers++
    Component.onDestruction: Activity.readers--

    Plate {
        id: plate
        visible: root.front !== null
        width: parent.width
        title: root.front?.label ?? ""
        subtitle: root.front && !root.front.paused ? `Until ${Qt.formatTime(new Date(Date.now() + root.front.remainingSeconds * 1000), "HH:mm")}` : ""

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            PlateFigure {
                plate: plate
                text: Duration.clock(root.front?.remainingSeconds ?? 0)
            }

            Item { Layout.fillWidth: true }

            Stamp {
                Layout.rightMargin: 6
                text: root.front?.paused ? "Paused" : "Running"
                fill: root.front?.paused ? Theme.warning : Theme.accent
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            PlateAction {
                ink: plate.ink
                icon: root.front?.paused ? "play_arrow" : "pause"
                label: root.front?.paused ? "Resume" : "Pause"
                onClicked: Timers.toggle(root.frontId)
            }

            PlateAction {
                visible: Pomodoro.session?.timer === root.frontId
                ink: plate.ink
                icon: "skip_next"
                label: "Skip"
                onClicked: Pomodoro.skip()
            }

            Item { Layout.fillWidth: true }

            PlateAction {
                ink: plate.ink
                icon: "close"
                label: "Cancel"
                onClicked: Timers.cancel(root.frontId)
            }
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
        detail: "A length, then a name"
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

    SectionTag {
        width: parent.width
        text: "Pomodoro"
        detail: `${Pomodoro.cycle.focus} · ${Pomodoro.cycle.shortBreak} · ${Pomodoro.cycle.longBreak} min`
    }

    RowLayout {
        width: parent.width
        spacing: 6

        Repeater {
            model: Pomodoro.cycle.rounds

            StateMark {
                required property int index

                tone: Pomodoro.active && index < Pomodoro.session.round ? "good" : "idle"
            }
        }

        Txt {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            text: Pomodoro.active ? Pomodoro.phases[Pomodoro.session.phase].label : ""
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }

        Chip {
            visible: Pomodoro.active
            icon: "skip_next"
            label: "Skip"
            onClicked: Pomodoro.skip()
        }

        Chip {
            icon: Pomodoro.active ? "stop" : "target"
            label: Pomodoro.active ? "Stop" : "Start focus"
            highlighted: Pomodoro.active
            onClicked: Pomodoro.toggle()
        }
    }
}
