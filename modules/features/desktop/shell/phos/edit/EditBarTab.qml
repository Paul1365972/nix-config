pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "../bar/Modules.js" as Modules

ColumnLayout {
    id: root

    property string dragId: ""
    property string hoverId: ""

    readonly property var zoneWells: [startWell, beforeWell, centerWell, afterWell, endWell]
    readonly property var hiddenIds: Modules.list.map(module => module.id).filter(id => !Look.hasModule(id))

    function wellAt(x: real, y: real): var {
        if (y > zoneRow.height + 3)
            return tray;
        const distance = well => Math.max(well.x - x, x - well.x - well.width, 0);
        return zoneWells.reduce((nearest, well) => distance(well) < distance(nearest) ? well : nearest);
    }

    function chipAt(x: real, y: real): string {
        const well = wellAt(x, y);
        const point = well.mapFromItem(board, x, y);
        return well.chipAt(point.x, point.y);
    }

    function carry(x: real, y: real): void {
        const well = wellAt(x, y);
        if (well.zone === "") {
            if (Look.hasModule(dragId))
                Look.hideModule(dragId);
            return;
        }
        const index = well.indexFor(well.mapFromItem(board, x, y).x, dragId);
        if (Look.bar.zones[well.zone].indexOf(dragId) !== index)
            Look.moveModule(dragId, well.zone, index);
    }

    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Label { text: "EDGE" }

        Segmented {
            Layout.preferredWidth: 210
            Layout.preferredHeight: 32
            options: [
                { key: "top", label: "Top", icon: "vertical_align_top" },
                { key: "bottom", label: "Bottom", icon: "vertical_align_bottom" }
            ]
            currentKey: Look.bar.edge
            onSelected: key => Look.setBarEdge(key)
        }

        Label {
            Layout.leftMargin: 14
            text: "SHELL"
        }

        Segmented {
            Layout.preferredWidth: 400
            Layout.preferredHeight: 32
            options: [
                { key: "console", label: "Console" },
                { key: "islands", label: "Islands" },
                { key: "pills", label: "Pills" },
                { key: "flat", label: "Flat" }
            ]
            currentKey: Look.bar.shell
            onSelected: key => Look.setBarShell(key)
        }

        Item { Layout.fillWidth: true }
    }

    Item {
        id: board
        Layout.fillWidth: true
        Layout.fillHeight: true

        RowLayout {
            id: zoneRow
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 50
            spacing: 8

            ZoneWell { id: startWell; zone: "start"; title: "START" }
            Item { Layout.fillWidth: true }
            ZoneWell { id: beforeWell; zone: "before"; title: "BEFORE" }
            ZoneWell { id: centerWell; zone: "center"; title: "CENTRE" }
            ZoneWell { id: afterWell; zone: "after"; title: "AFTER" }
            Item { Layout.fillWidth: true }
            ZoneWell { id: endWell; zone: "end"; title: "END" }
        }

        Well {
            id: tray
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 50
            zone: ""
            title: "HIDDEN"
            ids: root.hiddenIds
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: root.dragId !== "" ? Qt.ClosedHandCursor : root.hoverId !== "" ? Qt.OpenHandCursor : Qt.ArrowCursor
            onPressed: mouse => root.dragId = root.chipAt(mouse.x, mouse.y)
            onPositionChanged: mouse => {
                if (root.dragId !== "")
                    root.carry(mouse.x, mouse.y);
                else
                    root.hoverId = root.chipAt(mouse.x, mouse.y);
            }
            onReleased: mouse => {
                root.dragId = "";
                root.hoverId = root.chipAt(mouse.x, mouse.y);
            }
            onCanceled: root.dragId = ""
            onExited: root.hoverId = ""

            ModuleChip {
                visible: root.dragId !== ""
                x: parent.mouseX - width / 2
                y: parent.mouseY - height / 2
                moduleId: root.dragId
                lifted: true
            }
        }
    }

    component Label: Txt {
        color: Theme.textMuted
        font.pixelSize: 11
        font.weight: Font.ExtraBold
        font.letterSpacing: 1.3
    }

    component ModuleChip: Rectangle {
        id: chip

        required property string moduleId
        property bool lifted: false
        property bool muted: false

        readonly property var module: Modules.find(moduleId) ?? { label: "", icon: "" }
        readonly property bool hovered: root.dragId === "" && root.hoverId === moduleId
        readonly property color ink: lifted ? Theme.accentText : muted ? Theme.textMuted : Theme.text

        implicitWidth: glyph.width + Math.ceil(labelMetrics.advanceWidth) + 24
        implicitHeight: 26
        radius: Theme.radiusFull
        color: lifted ? Theme.accent : hovered ? Theme.surfaceHigh : Theme.surface
        border.width: Theme.borderWidth > 1 || hovered ? Theme.borderWidth : 1
        border.color: hovered ? Theme.accentInk : Theme.borderWidth > 1 ? Theme.frame : Theme.outline
        opacity: !lifted && root.dragId === moduleId ? 0.3 : 1
        rotation: lifted ? -3 : 0

        TextMetrics {
            id: labelMetrics
            text: chip.module.label
            font: label.font
        }

        Icon {
            id: glyph
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 15
            name: chip.module.icon
            size: 15
            color: chip.ink
        }

        Txt {
            id: label
            anchors { left: glyph.right; leftMargin: 5; right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter }
            text: chip.module.label
            color: chip.ink
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
        }
    }

    component ZoneWell: Well {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: naturalWidth
        Layout.maximumWidth: Math.max(Layout.minimumWidth, naturalWidth)
        Layout.minimumWidth: 76
        ids: Look.bar.zones[zone]
    }

    component Well: Rectangle {
        id: well

        required property string zone
        required property string title
        required property var ids
        property var chips: []

        readonly property string arrangement: ids.join(",")
        readonly property bool targeted: root.dragId !== "" && ids.includes(root.dragId)
        readonly property real gaps: 16 + Math.max(0, chips.length - 1) * row.spacing
        readonly property real naturalWidth: chips.reduce((total, chip) => total + chip.implicitWidth, gaps)
        readonly property real squeeze: Math.min(1, (width - gaps) / Math.max(1, naturalWidth - gaps))

        function collect(): void {
            chips = Array.from({ length: slots.count }, (unused, index) => slots.itemAt(index)).filter(Boolean);
        }

        function chipAt(x: real, y: real): string {
            const hit = chips.find(chip => x >= row.x + chip.x && x <= row.x + chip.x + chip.width && y >= row.y && y <= row.y + chip.height);
            return hit?.moduleId ?? "";
        }

        function indexFor(x: real, skipId: string): int {
            return chips.filter(chip => chip.moduleId !== skipId && row.x + chip.x + chip.width / 2 < x).length;
        }

        radius: Theme.radiusSmall
        color: Qt.alpha(Theme.text, targeted ? 0.1 : 0.05)
        border.width: targeted ? 2 : 1
        border.color: targeted ? Theme.accentInk : Qt.alpha(Theme.text, 0.14)

        Txt {
            x: 9
            y: 4
            text: well.title
            color: Theme.textFaint
            font.pixelSize: 9
            font.weight: Font.ExtraBold
            font.letterSpacing: 1.1
        }

        Row {
            id: row
            x: 8
            y: 18
            spacing: 5

            Repeater {
                model: well.arrangement === "" ? [] : well.arrangement.split(",")
                id: slots
                onItemAdded: well.collect()
                onItemRemoved: well.collect()

                ModuleChip {
                    required property string modelData

                    width: implicitWidth * well.squeeze
                    moduleId: modelData
                    muted: well.zone === ""
                }
            }
        }
    }
}
