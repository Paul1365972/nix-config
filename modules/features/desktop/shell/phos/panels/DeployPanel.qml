pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.components
import "../services/RelativeTime.js" as RelativeTime

Popout {
    id: root

    readonly property var stepIcons: ({ done: "check_circle", running: "sync", failed: "cancel", waiting: "radio_button_unchecked" })
    readonly property var stepTints: ({ done: Theme.accentInk, running: Theme.accentInk, failed: Theme.error, waiting: Theme.textFaint })
    readonly property var checkTones: ({ passed: "good", running: "warning", failed: "error" })
    readonly property bool deploying: Deploy.available && Deploy.phase !== "current"

    name: "deploy"
    cardWidth: 400

    Component.onCompleted: Deploy.watchers++
    Component.onDestruction: Deploy.watchers--

    RowLayout {
        width: parent.width
        spacing: 10

        BusyIcon {
            name: Deploy.faces[Deploy.phase].icon
            busy: Deploy.running
            color: Deploy.faces[Deploy.phase].severity === "calm" ? Theme.text : Deploy.tintOf(Deploy.faces[Deploy.phase])
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Txt {
                Layout.fillWidth: true
                text: Deploy.phase === "failed" && Deploy.failure ? Deploy.failure.title : Deploy.faces[Deploy.phase].label
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
            }

            Txt {
                Layout.fillWidth: true
                text: Deploy.available ? [Deploy.hostName, Deploy.branch].filter(Boolean).join(" on ") : "No response from comin"
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
            }
        }

        Chip {
            visible: Deploy.available
            icon: "sync"
            label: "Check now"
            onClicked: Deploy.fetch()
        }
    }

    Txt {
        visible: text !== ""
        width: parent.width
        text: Deploy.phase === "failed" ? Deploy.failure?.detail ?? "" : ""
        color: Theme.error
        font.pixelSize: Theme.fontSmall
        wrapMode: Text.Wrap
        maximumLineCount: 4
    }

    Column {
        visible: Deploy.applied.commit !== ""
        width: parent.width
        spacing: 2

        Txt {
            width: parent.width
            text: `Applied ${Deploy.applied.shortCommit}  ${RelativeTime.ago(Deploy.applied.endedAt, Shell.now)}`
            font.weight: Font.DemiBold
        }

        Txt {
            width: parent.width
            text: Deploy.applied.subject
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }

    RowLayout {
        visible: Deploy.rebootPending
        width: parent.width
        spacing: 8

        Icon {
            name: "update"
            color: Theme.warning
        }

        Txt {
            Layout.fillWidth: true
            text: "Restart to use the new kernel."
            wrapMode: Text.Wrap
        }

        Chip {
            icon: "restart_alt"
            label: "Restart…"
            onClicked: Shell.openSession(root.screen, "restart")
        }
    }

    SectionTag {
        visible: root.deploying
        width: parent.width
        text: "Latest on " + Deploy.branch
        detail: Deploy.targetCommit.slice(0, 7)
    }

    Box {
        visible: root.deploying
        width: parent.width
        height: 42
        color: "transparent"
        border.width: Theme.borderWidth
        border.color: Theme.outline

        RowLayout {
            anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
            spacing: 0

            Repeater {
                model: ScriptModel {
                    values: Deploy.steps
                    objectProp: "label"
                }

                RowLayout {
                    id: step

                    required property var modelData
                    required property int index

                    Layout.fillWidth: true
                    spacing: 6

                    Icon {
                        visible: step.index > 0
                        name: "chevron_right"
                        size: 16
                        color: Theme.textFaint
                    }

                    Item { Layout.fillWidth: true }

                    BusyIcon {
                        name: root.stepIcons[step.modelData.state]
                        size: 17
                        filled: step.modelData.state === "done"
                        busy: step.modelData.state === "running"
                        color: root.stepTints[step.modelData.state]
                    }

                    Txt {
                        text: step.modelData.label
                        color: step.modelData.state === "waiting" ? Theme.textFaint : Theme.text
                        font.pixelSize: Theme.fontSmall + 1
                        font.weight: Font.Bold
                    }

                    Item { Layout.fillWidth: true }
                }
            }
        }
    }

    RowLayout {
        visible: Deploy.checks !== null
        width: parent.width
        spacing: 8

        StateMark {
            Layout.leftMargin: 8
            tone: root.checkTones[Deploy.checks?.state] ?? "idle"
        }

        Txt {
            Layout.fillWidth: true
            text: Deploy.checks?.label ?? ""
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.DemiBold
        }

        Chip {
            implicitHeight: 28
            icon: "open_in_new"
            label: "GitHub"
            onClicked: {
                Qt.openUrlExternally(Deploy.checks.url);
                Shell.active = "";
            }
        }
    }

    SectionTag {
        visible: Deploy.history.length > 0
        width: parent.width
        text: "Recent deploys"
        detail: Deploy.fetchedAt ? `Fetched ${RelativeTime.ago(Deploy.fetchedAt, Shell.now)}` : ""
    }

    Column {
        visible: Deploy.history.length > 0
        width: parent.width

        Repeater {
            model: ScriptModel {
                values: Deploy.history.slice(0, 5)
                objectProp: "key"
            }

            RowLayout {
                id: past

                required property var modelData
                readonly property bool live: modelData.commit === Deploy.applied.commit

                width: parent.width
                height: 28
                spacing: 8

                StateMark {
                    Layout.leftMargin: 8
                    tone: past.modelData.failed ? "error" : past.live ? "good" : "idle"
                }

                Txt {
                    text: past.modelData.shortCommit
                    color: past.live ? Theme.text : Theme.textMuted
                    font.pixelSize: Theme.fontSmall + 1
                    font.weight: Font.Bold
                }

                Txt {
                    Layout.fillWidth: true
                    text: past.modelData.subject
                    color: past.live ? Theme.text : Theme.textMuted
                    font.pixelSize: Theme.fontSmall + 1
                }

                Txt {
                    Layout.rightMargin: 4
                    text: RelativeTime.ago(past.modelData.endedAt, Shell.now)
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall
                }
            }
        }
    }
}
