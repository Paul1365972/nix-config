pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme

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
    readonly property var wantedSlots: {
        void revision;
        const list = [];
        for (let index = 0; index < slots.count; index++) {
            const slot = slots.itemAt(index);
            if (slot?.wanted)
                list.push(slot);
        }
        return list;
    }
    readonly property var shownSlots: wantedSlots.filter(slot => slot.shown)
    readonly property var candidates: wantedSlots.filter(slot => !slot.module.elastic)
        .map(slot => ({ id: slot.modelData, width: slot.implicitWidth + spacing, urgent: slot.module.urgent === true }))
    readonly property real chevronWidth: (Theme.barShell === "pills" ? 34 : 28) + spacing
    readonly property int elasticCount: shownSlots.filter(slot => slot.module.elastic).length
    readonly property real rigidWidth: shownSlots.reduce((total, slot) => total + (slot.module.elastic ? 0 : slot.implicitWidth) + spacing, chevron === "" ? 0 : chevronWidth)

    spacing: Theme.barShell === "pills" ? 6 : 4

    Chevron { visible: root.chevron === "leading" }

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

    Chevron { visible: root.chevron === "trailing" }

    component Chevron: OverflowChip {
        Layout.alignment: Qt.AlignVCenter
        screen: root.screen
        preview: root.preview
    }
}
