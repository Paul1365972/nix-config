import QtQuick
import Quickshell
import qs.services

BarChip {
    id: root

    required property BarSlot slot
    property bool shown: true
    property bool clickable: true

    readonly property ShellScreen screen: slot.screen
    readonly property string face: slot.face
    readonly property var options: slot.options
    readonly property string panelName: slot.module.panel ?? ""
    readonly property bool interactive: !slot.preview
    readonly property bool panelOpen: panelName !== "" && Shell.isOpen(panelName, screen)

    highlighted: panelOpen
    enabled: clickable && interactive
    hoverEnabled: enabled

    onClicked: mouse => {
        if (panelName !== "" && mouse.button === Qt.LeftButton)
            Shell.toggle(panelName, screen);
    }
}
