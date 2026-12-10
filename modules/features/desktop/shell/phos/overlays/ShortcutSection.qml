pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.components

Column {
    id: root

    required property string title
    required property var rows

    spacing: 4

    Txt {
        bottomPadding: 4
        text: root.title
        color: Theme.accentInk
        font.pixelSize: Theme.fontSmall
        font.weight: Font.DemiBold
        font.letterSpacing: 1.4
        font.capitalization: Font.AllUppercase
    }

    Repeater {
        model: root.rows

        ShortcutRow {
            required property var modelData

            width: root.width
            label: modelData.label
            chords: modelData.chords
        }
    }
}
