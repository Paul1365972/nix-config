pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import qs.keybinds
import "../keybinds/KeyboardLayout.js" as Board
import "ShortcutColumns.js" as Columns

Overlay {
    id: root

    readonly property int margin: 32
    readonly property int padding: 24
    readonly property int headerSpacing: 18
    readonly property int columnGap: 36
    readonly property int sectionGap: 22
    readonly property real roomWidth: width - 2 * (margin + padding)
    readonly property real roomHeight: height - 2 * (margin + padding) - header.implicitHeight - headerSpacing
    readonly property real columnWidth: Math.min(344, roomWidth)
    readonly property int mostColumns: Math.max(1, Math.floor((roomWidth + columnGap) / (columnWidth + columnGap)))

    readonly property var sections: Keybinds.groups.map(section => ({ title: section.title, rows: rowsOf(section.rows) })).filter(section => section.rows.length > 0)
    readonly property var heights: {
        const measured = sections.map(() => 0);
        for (const child of board.contentItem.children)
            if (child instanceof ShortcutSection && child.index < measured.length)
                measured[child.index] = child.implicitHeight;
        return measured;
    }
    readonly property var arrangement: Columns.fitted(heights, sectionGap, roomHeight, mostColumns)
    readonly property var places: Columns.placed(heights, arrangement.columns, sectionGap)
    readonly property int columnCount: Math.max(1, arrangement.columns.length)

    function rowsOf(rows: var): var {
        return rows.map(row => ({ label: row.label, chords: chordsOf(row.binds.filter(bind => !bind.unbound)) })).filter(row => row.chords.length > 0);
    }

    function chordsOf(binds: var): var {
        const chords = [];
        for (const bind of binds) {
            const chord = chords.find(candidate => candidate.mask === bind.mask) ?? chords[chords.push({ mask: bind.mask, keys: [] }) - 1];
            chord.keys.push(bind.key);
        }
        return chords.map((chord, index) => capsOf(chord, index > 0));
    }

    function capsOf(chord: var, alternative: bool): var {
        const pressed = collapse(chord.keys).map((cap, index) => Object.assign({ alternative: index > 0 }, cap));
        const [first, ...rest] = [...Board.held(chord.mask), ...pressed];
        return [Object.assign({}, first, { alternative }), ...rest];
    }

    function collapse(names: var): var {
        const lowered = names.map(name => name.toLowerCase());
        const directions = ["left", "up", "down", "right"];
        if (lowered.length === directions.length && directions.every(direction => lowered.includes(direction)))
            return [{ icons: ["arrow_back", "arrow_upward", "arrow_downward", "arrow_forward"] }];
        if (lowered.length === 2 && lowered.includes("mouse_up") && lowered.includes("mouse_down"))
            return [{ icons: ["mouse"], label: "Scroll" }];
        if (names.length > 2 && names.every(name => /^[0-9]$/.test(name)))
            return [{ label: `${names[0]} … ${names[names.length - 1]}` }];
        return names.map(name => Board.cap(name, Keymap.spellings));
    }

    name: "shortcuts"

    Component.onCompleted: Keybinds.refresh()

    Card {
        anchors.centerIn: parent
        width: root.columnCount * root.columnWidth + (root.columnCount - 1) * root.columnGap + 2 * root.padding
        height: header.implicitHeight + root.headerSpacing + board.height + 2 * root.padding
        radius: Theme.radiusLarge

        MouseArea { anchors.fill: parent }

        RowLayout {
            id: header
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.padding }
            spacing: 12

            Icon { name: "keyboard"; size: 28; color: Theme.accentInk }
            Txt { Layout.fillWidth: true; text: "Shortcuts"; font.pixelSize: Theme.fontHeadline; font.weight: Font.DemiBold }
            Chip { icon: "edit"; label: "Edit"; onClicked: Shell.toggle("keybinds", Shell.screen) }
            IconButton { icon: "close"; onClicked: Shell.active = "" }
        }

        Flickable {
            id: board

            anchors { left: parent.left; right: parent.right; top: header.bottom; leftMargin: root.padding; rightMargin: root.padding; topMargin: root.headerSpacing }
            height: Math.min(root.arrangement.tallest, root.roomHeight)
            contentHeight: root.arrangement.tallest
            interactive: contentHeight > height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            focus: true

            Keys.onPressed: event => {
                const step = new Map([[Qt.Key_Up, -64], [Qt.Key_Down, 64], [Qt.Key_PageUp, -height], [Qt.Key_PageDown, height]]).get(event.key);
                if (step === undefined || !interactive)
                    return;
                contentY = Math.max(0, Math.min(contentHeight - height, contentY + step));
                event.accepted = true;
            }

            Repeater {
                model: root.sections

                ShortcutSection {
                    required property var modelData
                    required property int index

                    x: (root.places[index]?.column ?? 0) * (root.columnWidth + root.columnGap)
                    y: root.places[index]?.y ?? 0
                    width: root.columnWidth
                    title: modelData.title
                    rows: modelData.rows
                }
            }
        }

        Rectangle {
            visible: board.interactive
            x: board.x + board.width + (root.padding - width) / 2
            y: board.y + board.visibleArea.yPosition * board.height
            width: 4
            height: board.visibleArea.heightRatio * board.height
            radius: width / 2
            color: Theme.textFaint
        }
    }
}
