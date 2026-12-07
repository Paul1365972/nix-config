pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.components

Box {
    id: root

    property string label
    property var icons: []
    property bool accented: false
    readonly property color ink: accented ? Theme.accentText : Theme.text

    implicitWidth: Math.max(implicitHeight, glyphs.implicitWidth + 16)
    implicitHeight: 28
    radius: Theme.radiusSmall
    color: accented ? Theme.frame : Theme.outline

    Box {
        anchors { fill: parent; bottomMargin: 2 }
        radius: root.radius
        color: root.accented ? Theme.accent : Theme.surfaceHigh
        border.width: Theme.borderWidth > 1 ? 1.5 : 0
        border.color: Theme.frame

        Row {
            id: glyphs
            anchors.centerIn: parent
            spacing: 3

            Repeater {
                model: root.icons

                Icon {
                    required property string modelData
                    name: modelData
                    size: 16
                    color: root.ink
                }
            }

            Txt {
                visible: text !== ""
                text: root.label
                color: root.ink
                font.pixelSize: Theme.fontSmall
                font.weight: Font.Medium
            }
        }
    }
}
