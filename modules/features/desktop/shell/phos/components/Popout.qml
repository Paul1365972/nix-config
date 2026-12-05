import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.theme
import qs.services

PanelWindow {
    id: root

    required property Item anchorItem
    required property QsWindow barWindow
    required property string name
    property int cardWidth: 380
    default property alias content: column.data

    screen: barWindow.screen
    anchors { top: !Theme.rice.barBottom; bottom: Theme.rice.barBottom; left: true; right: true }
    implicitHeight: card.height + 12
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    mask: Region { item: card }
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: `phos-${name}`
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    HyprlandFocusGrab {
        active: true
        windows: [root, root.barWindow]
        onCleared: {
            if (Shell.active === root.name && Shell.screen === root.screen)
                Shell.active = "";
        }
    }

    Card {
        id: card

        readonly property real anchorCenter: root.anchorItem.mapToItem(null, root.anchorItem.width / 2, 0).x

        x: Math.max(8, Math.min(root.width - width - 8, anchorCenter - width / 2))
        y: Theme.rice.barBottom ? root.height - height - 6 : 6
        width: root.cardWidth
        height: column.implicitHeight + Theme.padding * 2

        Column {
            id: column
            x: Theme.padding
            y: Theme.padding
            width: parent.width - Theme.padding * 2
            spacing: Theme.spacing + 4
            focus: true
            Keys.onEscapePressed: Shell.active = ""
        }
    }
}
