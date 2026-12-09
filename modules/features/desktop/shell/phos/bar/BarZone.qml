pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import "Fit.js" as Fit

RowLayout {
    id: root

    required property ShellScreen screen
    required property var barWindow
    property var moduleIds: []
    property bool preview: false
    property real elasticWidth: 200
    property var dropped: []
    property string chevron: ""
    property int revision: 0

    readonly property string arrangement: moduleIds.join(",")
    readonly property var loadedSlots: {
        void revision;
        return Array.from({ length: slots.count }, (unused, index) => slots.itemAt(index)).filter(slot => slot?.item);
    }
    readonly property var wantedSlots: loadedSlots.filter(slot => slot.wanted)
    readonly property var presentSlots: loadedSlots.filter(slot => slot.present)
    readonly property var absences: loadedSlots.filter(slot => slot.item.absenceReason !== "")
        .reduce((found, slot) => Object.assign(found, { [slot.modelData]: slot.item.absenceReason }), {})
    readonly property var shownSlots: wantedSlots.filter(slot => slot.shown)
    readonly property var candidates: wantedSlots.filter(slot => !slot.elastic)
        .map(slot => ({ id: slot.modelData, width: slot.item.displayWidth + spacing, importance: Fit.importance(slot.item.idle, slot.module) }))
    readonly property real chevronWidth: (Theme.barShell === "pills" ? 34 : 28) + spacing
    readonly property int elasticCount: shownSlots.filter(slot => slot.elastic).length
    readonly property real rigidWidth: presentSlots.reduce((total, slot) => total + (slot.elastic ? 0 : slot.footprint) + spacing, chevron === "" ? 0 : chevronWidth)

    spacing: Theme.barShell === "pills" ? 6 : 4

    Chevron { wanted: root.chevron === "leading" }

    Repeater {
        id: slots
        model: root.arrangement === "" ? [] : root.arrangement.split(",")
        onItemAdded: root.revision++
        onItemRemoved: root.revision++

        BarSlot {
            screen: root.screen
            barWindow: root.barWindow
            preview: root.preview
            elasticWidth: root.elasticWidth
            overflowed: root.dropped.includes(modelData)
        }
    }

    Chevron { wanted: root.chevron === "trailing" }

    component Chevron: OverflowChip {
        property bool wanted: false
        property real footprint: wanted ? implicitWidth : 0

        Layout.alignment: Qt.AlignVCenter
        Layout.preferredWidth: footprint
        visible: footprint > 0
        opacity: wanted ? 1 : 0
        screen: root.screen
        preview: root.preview

        Behavior on footprint { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
    }
}
