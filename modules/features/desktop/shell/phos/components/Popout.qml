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

    readonly property int shadowMargin: Theme.hardShadow + 4
    readonly property real anchorCenter: anchorItem.mapToItem(null, anchorItem.width / 2, 0).x
    readonly property int screenWidth: barWindow.screen?.width ?? 1600
    readonly property int clampedLeft: Math.round(Math.max(8, Math.min(screenWidth - cardWidth - shadowMargin - 8, anchorCenter - cardWidth / 2)))

    screen: barWindow.screen
    anchors { top: !Theme.rice.barBottom; bottom: Theme.rice.barBottom; left: true }
    margins.left: clampedLeft
    implicitWidth: cardWidth + shadowMargin
    implicitHeight: card.height + shadowMargin + 12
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

        property real reveal: 0

        x: 0
        y: (Theme.rice.barBottom ? root.height - height - root.shadowMargin - 4 : 6) + (1 - reveal) * (Theme.rice.barBottom ? 12 : -10)
        width: root.cardWidth
        height: column.implicitHeight + Theme.padding * 2
        opacity: reveal
        scale: 0.94 + 0.06 * reveal
        transformOrigin: Theme.rice.barBottom ? Item.Bottom : Item.Top

        Component.onCompleted: revealAnim.start()

        NumberAnimation {
            id: revealAnim
            target: card
            property: "reveal"
            from: 0
            to: 1
            duration: Theme.rice.motion === "snap" ? 120 : 210
            easing.type: Theme.rice.motion === "spring" ? Easing.OutBack : Easing.OutCubic
            easing.overshoot: 0.85
        }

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
