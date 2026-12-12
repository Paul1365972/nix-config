import QtQuick
import qs.theme
import qs.components

Clickable {
    property color chipFill: "transparent"

    readonly property bool pillFrame: Theme.barShell === "pills"
    readonly property int padding: pillFrame ? 12 : 8
    readonly property int paddingTight: padding / 2

    implicitHeight: pillFrame ? Theme.barHeight : 26
    radius: Theme.radiusFull
    restColor: pillFrame ? Theme.barSurface : chipFill
    showBorder: pillFrame
    tactileShadow: pillFrame && Theme.hardShadow > 0
}
