import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components

BarChip {
    id: root

    required property ShellScreen screen
    required property bool preview

    readonly property string panelName: "overflow"
    readonly property bool shown: visible

    implicitWidth: pillFrame ? 34 : 28
    chipBorder: Theme.look.comicChips
    highlighted: Shell.isOpen(panelName, screen)
    enabled: !preview
    hoverEnabled: enabled
    onClicked: Shell.toggle(panelName, screen)
    onShownChanged: {
        if (preview)
            return;
        if (shown)
            Bars.setAnchor(panelName, screen, root);
        else
            Bars.clearAnchor(panelName, screen, root);
    }
    Component.onDestruction: Bars.clearAnchor(panelName, screen, root)

    Icon {
        anchors.centerIn: parent
        name: "more_horiz"
        size: 17
        color: root.highlighted ? Theme.accentText : Theme.barText
    }
}
