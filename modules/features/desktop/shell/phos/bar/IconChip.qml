import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

BarModule {
    id: root

    property string label: ""
    property color ink: Theme.barText

    readonly property color glyphColor: highlighted ? Theme.accentText : ink

    implicitWidth: label !== "" ? row.implicitWidth + padding * 2 : implicitHeight
    chipBorder: Theme.look.comicChips

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        Icon {
            name: root.slot.module.icon
            size: 17
            filled: root.highlighted
            color: root.glyphColor
        }

        Txt {
            visible: root.label !== ""
            text: root.label
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.Bold
            color: root.glyphColor
        }
    }
}
