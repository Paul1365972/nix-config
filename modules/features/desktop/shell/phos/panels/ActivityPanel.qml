pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services
import qs.components

Popout {
    name: "activity"
    cardWidth: 340

    Component.onCompleted: Activity.readers++
    Component.onDestruction: Activity.readers--

    SectionTag {
        width: parent.width
        text: "Running"
        detail: Activity.count === 0 ? "" : `${Activity.count}`
    }

    Column {
        visible: Activity.count > 0
        width: parent.width
        spacing: 4

        Repeater {
            model: Activity.ids

            ActivityRow {
                required property string modelData

                width: parent.width
                activityId: modelData
            }
        }
    }

    EmptyState {
        visible: Activity.count === 0
        width: parent.width
        icon: "motion_photos_paused"
        detail: "Nothing is running in the background."
    }
}
