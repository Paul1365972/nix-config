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

    Plate {
        id: plate
        width: parent.width
        title: "Deploy"
        subtitle: [Deploy.hostName, Deploy.branch].filter(Boolean).join(" · ")

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            PlateFigure {
                plate: plate
                text: Deploy.applied.shortCommit || "–"
                font.pixelSize: 40
            }

            Item { Layout.fillWidth: true }

            Stamp {
                Layout.rightMargin: 6
                text: Deploy.faces[Deploy.phase].label
                fill: Deploy.tintOf(Deploy.faces[Deploy.phase])
            }
        }

        Txt {
            Layout.fillWidth: true
            text: Deploy.available ? Deploy.applied.subject : "The comin agent does not answer."
            color: plate.ink
            font.weight: Font.DemiBold
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Icon {
                visible: Deploy.applied.commit !== ""
                name: "schedule"
                size: 16
                color: plate.inkMuted
            }

            Txt {
                Layout.fillWidth: true
                text: Deploy.applied.commit !== "" ? `Applied ${RelativeTime.ago(Deploy.applied.endedAt, Shell.now)}` : ""
                color: plate.inkMuted
                font.pixelSize: Theme.fontSmall
                font.weight: Font.DemiBold
            }

            PlateAction {
                visible: Deploy.available
                ink: plate.ink
                icon: "sync"
                label: "Check now"
                onClicked: Deploy.fetch()
            }
        }
    }

    Notice {
        visible: Deploy.failure !== null
        tint: Theme.error
        icon: "error"
        title: Deploy.failure?.title ?? ""
        detail: Deploy.failure?.detail ?? ""
    }

    Notice {
        visible: Deploy.rebootPending
        tint: Theme.warning
        icon: "update"
        title: "Restart pending"
        detail: "Restart to use the new kernel."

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
        detail: Deploy.remote ? `Fetched ${RelativeTime.ago(Deploy.fetchedAt, Shell.now)}` : ""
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

    component Notice: Box {
        id: notice

        required property color tint
        property string icon
        property string title
        property string detail
        default property alias action: actions.data

        width: parent.width
        height: body.implicitHeight + 20
        color: Qt.alpha(tint, 0.14)
        border.width: Math.max(1, Theme.borderWidth)
        border.color: tint

        RowLayout {
            id: body
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
            spacing: 10

            Rectangle {
                Layout.alignment: Qt.AlignTop
                implicitWidth: 26
                implicitHeight: 26
                radius: Theme.radiusSmall
                color: notice.tint

                Icon {
                    anchors.centerIn: parent
                    name: notice.icon
                    size: 17
                    color: Theme.accentText
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Txt {
                    Layout.fillWidth: true
                    text: notice.title
                    font.weight: Font.Bold
                }

                Txt {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: notice.detail
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    wrapMode: Text.Wrap
                    maximumLineCount: 4
                }
            }

            Row {
                id: actions
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
