pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.components

Row {
    id: root

    property var caps: []

    spacing: 4

    Repeater {
        model: root.caps

        Row {
            id: entry
            required property var modelData

            spacing: 4

            Txt {
                visible: entry.modelData.alternative ?? false
                height: 26
                text: "or"
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }

            Keycap {
                label: entry.modelData.label ?? ""
                icons: entry.modelData.icons ?? []
                accented: entry.modelData.accented ?? false
            }
        }
    }
}
