import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components

Clickable {
    id: root

    required property ShellScreen screen
    property string moduleId: ""
    property string panelName: ""
    property var registerAnchor: null
    property bool interactive: true
    property bool pillFrame: Theme.rice.barShell === "pills"
    property color chipFill: "transparent"
    property bool chipBorder: false
    property real padX: 8

    readonly property bool panelOpen: panelName !== "" && Shell.isOpen(panelName, screen)

    implicitHeight: pillFrame ? Theme.barHeight : (Theme.rice.comicChips ? 28 : 26)
    radius: pillFrame ? Theme.radiusFull : (Theme.rice.comicChips ? Theme.radiusSmall : Theme.radiusFull)
    restColor: pillFrame ? Theme.barSurface : chipFill
    showBorder: pillFrame || chipBorder
    tactileShadow: pillFrame && Theme.hardShadow > 0
    highlighted: panelOpen
    highlightColor: Theme.accent
    enabled: interactive
    hoverEnabled: interactive

    onClicked: {
        if (panelName !== "" && interactive) {
            if (registerAnchor)
                registerAnchor(panelName, root);
            Shell.toggle(panelName, screen);
        }
    }

    Component.onCompleted: {
        if (panelName !== "" && registerAnchor)
            registerAnchor(panelName, root);
    }

    onPanelNameChanged: {
        if (panelName !== "" && registerAnchor)
            registerAnchor(panelName, root);
    }
}
