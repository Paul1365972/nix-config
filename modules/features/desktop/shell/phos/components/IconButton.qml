import QtQuick
import qs.theme

Clickable {
    id: root

    property alias icon: glyph.name
    property alias iconSize: glyph.size
    property alias filled: glyph.filled
    property color iconColor: highlighted ? Theme.accentText : Theme.text

    implicitWidth: 34
    implicitHeight: 34

    Icon {
        id: glyph

        anchors.centerIn: parent
        color: root.iconColor
    }
}
