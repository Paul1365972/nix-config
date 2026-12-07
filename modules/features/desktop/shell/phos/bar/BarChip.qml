import QtQuick
import qs.theme
import qs.components

Clickable {
    property color chipFill: "transparent"
    property bool chipBorder: false

    readonly property bool pillFrame: Theme.barShell === "pills"

    implicitHeight: pillFrame ? Theme.barHeight : (Theme.look.comicChips ? 28 : 26)
    radius: pillFrame || !Theme.look.comicChips ? Theme.radiusFull : Theme.radiusSmall
    restColor: pillFrame ? Theme.barSurface : chipFill
    showBorder: pillFrame || chipBorder
    tactileShadow: pillFrame && Theme.hardShadow > 0
}
