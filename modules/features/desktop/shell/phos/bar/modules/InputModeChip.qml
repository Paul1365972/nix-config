import QtQuick
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    shown: InputMode.available || !interactive
    implicitWidth: pillFrame ? 34 : 28
    chipBorder: Theme.look.comicChips
    chipFill: InputMode.composing ? Theme.accent : "transparent"
    highlighted: pillFrame && InputMode.composing
    onClicked: InputMode.toggle()

    Txt {
        anchors.centerIn: parent
        text: InputMode.glyph
        color: InputMode.composing ? Theme.accentText : Theme.barText
        font.pixelSize: Theme.fontSmall + 2
        font.weight: Font.Bold
    }
}
