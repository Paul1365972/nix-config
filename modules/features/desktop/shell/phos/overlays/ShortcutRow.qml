pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.components
import qs.keybinds

Item {
    id: root

    required property string label
    required property var chords

    readonly property int gap: 16
    readonly property int spacing: 4
    readonly property var measured: {
        const sizes = root.chords.map(() => ({ width: 0, height: 0 }));
        for (const child of keys.children)
            if (child instanceof KeyChord && child.index < sizes.length)
                sizes[child.index] = { width: child.implicitWidth, height: child.implicitHeight };
        return sizes;
    }
    readonly property real room: Math.min(width, Math.max(...measured.map(size => size.width), width - gap - text.implicitWidth))
    readonly property var lines: {
        const packed = [];
        measured.forEach((size, index) => {
            const line = packed[packed.length - 1];
            if (line !== undefined && line.width + spacing + size.width <= room) {
                line.members.push(index);
                line.width += spacing + size.width;
                line.height = Math.max(line.height, size.height);
            } else {
                const above = packed[packed.length - 1];
                packed.push({ members: [index], width: size.width, height: size.height, y: above === undefined ? 0 : above.y + above.height + spacing });
            }
        });
        return packed;
    }
    readonly property var places: {
        const found = [];
        for (const line of lines) {
            let x = width - line.width;
            for (const index of line.members) {
                found[index] = { x: x, y: line.y };
                x += measured[index].width + spacing;
            }
        }
        return found;
    }
    readonly property real keysWidth: Math.max(0, ...lines.map(line => line.width))
    readonly property real keysHeight: lines.length === 0 ? 0 : lines[lines.length - 1].y + lines[lines.length - 1].height
    readonly property real labelLineHeight: text.lineCount > 0 ? text.contentHeight / text.lineCount : text.contentHeight
    readonly property real firstLineHeight: lines.length === 0 ? labelLineHeight : lines[0].height

    implicitHeight: Math.max(text.y + text.implicitHeight, keysHeight)

    Txt {
        id: text

        y: Math.max(0, (root.firstLineHeight - root.labelLineHeight) / 2)
        width: root.width - root.gap - root.keysWidth
        text: root.label
        color: Theme.textMuted
        wrapMode: Text.Wrap
        elide: Text.ElideNone
        verticalAlignment: Text.AlignTop
    }

    Item {
        id: keys

        anchors.fill: parent

        Repeater {
            model: root.chords

            KeyChord {
                required property var modelData
                required property int index

                x: root.places[index]?.x ?? 0
                y: root.places[index]?.y ?? 0
                caps: modelData
            }
        }
    }
}
