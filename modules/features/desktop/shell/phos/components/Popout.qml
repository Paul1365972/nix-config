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

    readonly property bool fromLeftRail: Theme.barIsLeftRail
    readonly property int shadowMargin: Theme.hardShadow + 4
    readonly property real anchorCenterX: anchorItem.mapToItem(null, anchorItem.width / 2, 0).x
    readonly property real anchorCenterY: anchorItem.mapToItem(null, 0, anchorItem.height / 2).y
    readonly property int screenWidth: barWindow.screen?.width ?? 1600
    readonly property int screenHeight: barWindow.screen?.height ?? 1000
    readonly property int clampedLeft: Math.round(Math.max(8, Math.min(screenWidth - cardWidth - shadowMargin - 8, anchorCenterX - cardWidth / 2)))
    readonly property int clampedTop: Math.round(Math.max(12, Math.min(screenHeight - implicitHeight - 12, anchorCenterY - implicitHeight / 2)))

    screen: barWindow.screen
    anchors {
        top: fromLeftRail || !Theme.rice.barBottom
        bottom: !fromLeftRail && Theme.rice.barBottom
        left: true
    }
    margins {
        left: fromLeftRail ? Theme.barWidth + Theme.barInset + 10 : clampedLeft
        top: fromLeftRail ? clampedTop : 0
    }
    implicitWidth: cardWidth + shadowMargin + (fromLeftRail ? 12 : 0)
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

        x: root.fromLeftRail ? 4 + (1 - reveal) * -14 : 0
        y: root.fromLeftRail
            ? 4
            : (Theme.rice.barBottom ? root.height - height - root.shadowMargin - 4 : 6) + (1 - reveal) * (Theme.rice.barBottom ? 12 : -10)
        width: root.cardWidth
        height: column.implicitHeight + Theme.padding * 2
        opacity: reveal
        scale: 0.94 + 0.06 * reveal
        transformOrigin: root.fromLeftRail ? Item.Left : Theme.rice.barBottom ? Item.Bottom : Item.Top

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
