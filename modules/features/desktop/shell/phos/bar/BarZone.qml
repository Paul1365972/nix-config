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
    property var registerAnchor: null
    property bool preview: false
    property real elasticWidth: 200
    property int revision: 0

    readonly property string arrangement: moduleIds.join(",")
    readonly property var shownSlots: {
        void revision;
        const list = [];
        for (let index = 0; index < slots.count; index++) {
            const slot = slots.itemAt(index);
            if (slot?.shown)
                list.push(slot);
        }
        return list;
    }
    readonly property int elasticCount: shownSlots.filter(slot => slot.module.elastic).length
    readonly property real rigidWidth: shownSlots.reduce((total, slot) => total + (slot.module.elastic ? 0 : slot.width) + spacing, 0)

    spacing: Theme.barShell === "pills" ? 6 : 4

    Repeater {
        id: slots
        model: root.arrangement === "" ? [] : root.arrangement.split(",")
        onItemAdded: root.revision++
        onItemRemoved: root.revision++

        BarSlot {
            screen: root.screen
            barWindow: root.barWindow
            registerAnchor: root.registerAnchor
            preview: root.preview
            elasticWidth: root.elasticWidth
        }
    }
}
