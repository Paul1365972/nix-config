import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.theme
import qs.services

PanelWindow {
    id: root

    required property string name
    property Item anchorItem: Bars.anchor(name, screen)
    property QsWindow barWindow: Bars.window(screen)
    property int cardWidth: 380
    property var extraGrabWindows: []
    property bool fromBottom: Theme.barBottom
    default property alias content: column.data

    readonly property int shadowMargin: Theme.hardShadow + 4
    readonly property real anchorCenterX: anchorItem ? anchorItem.mapToItem(null, anchorItem.width / 2, 0).x : (screenWidth / 2)
    readonly property int screenWidth: screen?.width ?? 1600
    readonly property int clampedLeft: Math.round(Math.max(8, Math.min(screenWidth - cardWidth - shadowMargin - 8, anchorCenterX - cardWidth / 2)))

    screen: Shell.screen
    anchors {
        top: !fromBottom
        bottom: fromBottom
        left: true
    }
    margins.left: clampedLeft
    implicitWidth: cardWidth + shadowMargin
    implicitHeight: card.height + shadowMargin + 12
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    mask: Region { item: card }
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: `phos-panel-${name}`
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    HyprlandFocusGrab {
        active: true
        windows: [root, root.barWindow, ...root.extraGrabWindows].filter(Boolean)
        onCleared: {
            if (Shell.active === root.name && Shell.screen === root.screen)
                Shell.active = "";
        }
    }

    Card {
        id: card

        property real reveal: 0

        x: 0
        y: (root.fromBottom ? root.height - height - root.shadowMargin - 4 : 6) + (1 - reveal) * (root.fromBottom ? 12 : -10)
        width: root.cardWidth
        height: column.implicitHeight + Theme.padding * 2
        opacity: reveal
        scale: 0.94 + 0.06 * reveal
        transformOrigin: root.fromBottom ? Item.Bottom : Item.Top

        Component.onCompleted: revealAnim.start()

        NumberAnimation {
            id: revealAnim
            target: card
            property: "reveal"
            from: 0
            to: 1
            duration: Theme.look.motion === "snap" ? 120 : 210
            easing.type: Theme.look.motion === "spring" ? Easing.OutBack : Easing.OutCubic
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
