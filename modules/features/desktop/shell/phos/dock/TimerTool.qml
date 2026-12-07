import QtQuick
import qs.services
import qs.components
import "../services/Duration.js" as Duration

DockTool {
    id: root

    readonly property var timer: Timers.soonest ?? Timers.timers[0] ?? null

    icon: timer ? "" : "timer"
    panel: "timer"
    anchorsPanel: true

    ProgressRing {
        visible: root.timer !== null
        anchors.verticalCenter: parent.verticalCenter
        width: 24
        height: 24
        fraction: root.timer ? 1 - root.timer.progress : 0
        tint: root.ink
        opacity: root.timer?.paused ? 0.55 : 1

        Icon {
            anchors.centerIn: parent
            name: root.timer?.paused ? "pause" : Pomodoro.icon(root.timer?.id ?? "")
            size: 13
            filled: true
            color: root.ink
        }
    }

    Figures {
        visible: root.timer !== null
        anchors.verticalCenter: parent.verticalCenter
        text: Duration.clock(root.timer?.remainingSeconds ?? 0)
        color: root.ink
    }
}
