pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."
import "../../services/RelativeTime.js" as RelativeTime

WidgetCard {
    id: root

    readonly property var stepTones: ({ done: "good", running: "warning", failed: "error" })

    implicitWidth: 300
    implicitHeight: column.implicitHeight + 24

    Component.onCompleted: Deploy.readers++
    Component.onDestruction: Deploy.readers--

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 12 }
        spacing: 8

        WidgetHeading {
            Layout.fillWidth: true
            icon: "rocket_launch"
            title: "Deploy"
            detail: [Deploy.hostName, Deploy.branch].filter(Boolean).join(" · ")
            badge: Deploy.face.label
            badgeTint: Deploy.attention === "" ? Theme.surfaceHigh : Qt.alpha(Deploy.tint, 0.3)
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Txt {
                text: Deploy.applied.shortCommit || "–"
                font.pixelSize: Theme.fontTitle
                font.weight: Font.Bold
            }

            Txt {
                Layout.fillWidth: true
                text: Deploy.available ? Deploy.applied.subject : "The comin agent does not answer."
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Repeater {
                model: Deploy.steps

                RowLayout {
                    id: step

                    required property var modelData

                    spacing: 5

                    StateMark { tone: root.stepTones[step.modelData.state] ?? "idle" }

                    Txt {
                        text: step.modelData.label
                        color: step.modelData.state === "waiting" ? Theme.textFaint : Theme.textMuted
                        font.pixelSize: Theme.fontSmall - 1
                        font.weight: Font.Bold
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Txt {
                text: Deploy.applied.commit !== "" ? RelativeTime.ago(Deploy.applied.endedAt, Shell.now) : ""
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall - 1
            }
        }
    }
}
