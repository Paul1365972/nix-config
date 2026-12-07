pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    readonly property int shownApplications: 5
    readonly property int shownCategories: 4
    readonly property int difference: ScreenTime.todaySeconds - ScreenTime.averageSeconds
    readonly property var hoveredDay: ScreenTime.days[week.hovered] ?? null

    name: "screenTime"
    cardWidth: 400

    Component.onCompleted: ScreenTime.watchers++
    Component.onDestruction: ScreenTime.watchers--

    Plate {
        id: plate
        visible: ScreenTime.answered
        width: parent.width
        title: "Screen time"
        subtitle: ScreenTime.today.date ?? ""

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            PlateFigure {
                plate: plate
                text: ScreenTime.format(ScreenTime.todaySeconds)
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Txt {
                    Layout.fillWidth: true
                    text: "active today"
                    color: plate.ink
                    font.weight: Font.Bold
                }

                Txt {
                    Layout.fillWidth: true
                    visible: ScreenTime.averageSeconds > 0
                    text: `${ScreenTime.format(Math.abs(root.difference))} ${root.difference >= 0 ? "over" : "under"} the usual`
                    color: plate.inkMuted
                    font.pixelSize: Theme.fontSmall
                }
            }
        }
    }

    SectionTag {
        visible: ScreenTime.answered
        width: parent.width
        text: "Seven days"
        detail: root.hoveredDay
            ? `${root.hoveredDay.date} · ${ScreenTime.format(root.hoveredDay.seconds)}`
            : ScreenTime.averageSeconds > 0 ? `${ScreenTime.format(ScreenTime.averageSeconds)} on a usual day` : ""
    }

    DayBars {
        id: week
        visible: ScreenTime.answered
        width: parent.width
        days: ScreenTime.days
    }

    SectionTag {
        visible: ScreenTime.answered && ScreenTime.today.applications.length > 0
        width: parent.width
        text: "Applications"
        detail: ScreenTime.today.applications.length > root.shownApplications ? `Top ${root.shownApplications} of ${ScreenTime.today.applications.length}` : ""
    }

    Column {
        visible: ScreenTime.answered && ScreenTime.today.applications.length > 0
        width: parent.width
        spacing: 4

        Repeater {
            model: Math.min(root.shownApplications, ScreenTime.today.applications.length)

            Share {
                required property int index
                readonly property var usage: ScreenTime.today.applications[index] ?? ({ name: "", seconds: 0 })
                readonly property var described: ScreenTime.application(usage.name)

                label: described.name
                image: described.icon
                seconds: usage.seconds
                longest: ScreenTime.today.applications[0]?.seconds ?? 0
            }
        }
    }

    SectionTag {
        visible: ScreenTime.answered && ScreenTime.today.categories.length > 0
        width: parent.width
        text: "Categories"
        detail: ScreenTime.today.categories.length > root.shownCategories ? `Top ${root.shownCategories} of ${ScreenTime.today.categories.length}` : ""
    }

    Column {
        visible: ScreenTime.answered && ScreenTime.today.categories.length > 0
        width: parent.width
        spacing: 4

        Repeater {
            model: Math.min(root.shownCategories, ScreenTime.today.categories.length)

            Share {
                required property int index
                readonly property var usage: ScreenTime.today.categories[index] ?? ({ name: "", seconds: 0 })

                label: usage.name
                seconds: usage.seconds
                longest: ScreenTime.today.categories[0]?.seconds ?? 0
            }
        }
    }

    EmptyState {
        visible: !ScreenTime.answered
        width: parent.width
        icon: "hourglass_disabled"
        title: "No screen time yet"
        detail: ScreenTime.failure !== "" ? `${ScreenTime.failure} at ${ScreenTime.endpoint}` : "Asking ActivityWatch"
    }

    component Share: RowLayout {
        id: share

        property string label
        property string image
        property int seconds
        property int longest

        width: parent.width
        height: 26
        spacing: 10

        IconImage {
            visible: share.image !== ""
            Layout.leftMargin: 4
            implicitSize: 18
            source: share.image
            asynchronous: true
        }

        Txt {
            Layout.preferredWidth: share.image !== "" ? 112 : 136
            Layout.leftMargin: share.image !== "" ? 0 : 4
            text: share.label
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.DemiBold
        }

        Meter {
            Layout.fillWidth: true
            fraction: share.longest > 0 ? share.seconds / share.longest : 0
        }

        Txt {
            Layout.preferredWidth: 58
            Layout.rightMargin: 4
            horizontalAlignment: Text.AlignRight
            text: ScreenTime.format(share.seconds)
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
        }
    }
}
