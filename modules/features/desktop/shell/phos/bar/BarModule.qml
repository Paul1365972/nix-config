import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components

Clickable {
    id: root

    required property BarSlot slot
    property bool shown: true
    property bool clickable: true
    property color chipFill: "transparent"
    property bool chipBorder: false

    readonly property ShellScreen screen: slot.screen
    readonly property string panelName: slot.module.panel ?? ""
    readonly property bool interactive: !slot.preview
    readonly property bool pillFrame: Theme.barShell === "pills"
    readonly property bool panelOpen: panelName !== "" && Shell.isOpen(panelName, screen)

    implicitHeight: pillFrame ? Theme.barHeight : (Theme.look.comicChips ? 28 : 26)
    radius: pillFrame || !Theme.look.comicChips ? Theme.radiusFull : Theme.radiusSmall
    restColor: pillFrame ? Theme.barSurface : chipFill
    showBorder: pillFrame || chipBorder
    tactileShadow: pillFrame && Theme.hardShadow > 0
    highlighted: panelOpen
    enabled: clickable && interactive
    hoverEnabled: enabled

    onClicked: mouse => {
        if (panelName !== "" && mouse.button === Qt.LeftButton)
            Shell.toggle(panelName, screen);
    }
}
