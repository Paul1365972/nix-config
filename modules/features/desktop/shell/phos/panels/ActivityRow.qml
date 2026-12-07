pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services
import qs.components

EntryRow {
    id: root

    required property string activityId

    readonly property var activity: Activity.find(activityId)
    readonly property var actions: ["primary", "secondary"].filter(action => activity?.[action])

    title: activity?.label ?? ""
    detail: [Activity.readout(activity), activity?.paused ? "Paused" : "", activity?.detail].filter(Boolean).join(" · ")
    tile: ActivityMark {
        anchors.centerIn: parent
        activity: root.activity
        tint: Activity.tint(root.activity, Theme.accentInk)
        size: 26
    }

    Repeater {
        model: root.actions

        IconButton {
            required property string modelData

            implicitWidth: 32
            implicitHeight: 32
            restColor: Theme.surfaceHigh
            showBorder: Theme.borderWidth > 1
            icon: root.activity?.[modelData]?.icon ?? ""
            iconSize: 18
            onClicked: Activity.run(root.activityId, modelData)
        }
    }
}
