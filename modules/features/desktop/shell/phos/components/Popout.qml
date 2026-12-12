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
    property bool fromBottom: Theme.barBottom
    default property alias content: column.data

    readonly property bool shown: Shell.active === name
    readonly property bool present: shown || card.reveal > 0
    readonly property int shadowMargin: Theme.hardShadow + 4
    readonly property int screenWidth: screen?.width ?? 1600
    readonly property int heightLimit: (screen?.height ?? 1000) - Theme.barExclusiveZone - 16
    readonly property int contentLimit: heightLimit - shadowMargin - 10 - 2 * Theme.padding
    readonly property int contentSpacing: Theme.spacing + 4
    readonly property real anchorCenterX: {
        let center = anchorItem ? anchorItem.width / 2 : screenWidth / 2;
        for (let item = anchorItem; item; item = item.parent)
            center += item.x;
        return center;
    }
    readonly property int clampedLeft: Math.round(Math.max(8, Math.min(screenWidth - cardWidth - shadowMargin - 8, anchorCenterX - cardWidth / 2)))

    screen: Shell.screen
    onShownChanged: screen = shown ? Qt.binding(() => Shell.screen) : screen
    anchors {
        top: !fromBottom
        bottom: fromBottom
        left: true
    }
    margins.left: clampedLeft
    implicitWidth: cardWidth + shadowMargin
    implicitHeight: heightLimit
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    mask: Region { item: hitbox }
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: `phos-panel-${name}`
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    HyprlandFocusGrab {
        active: root.shown
        windows: [root, root.barWindow, root.anchorItem?.QsWindow?.window].filter(Boolean)
        onCleared: {
            if (Shell.isOpen(root.name, root.screen))
                Shell.active = "";
        }
    }

    Item {
        id: hitbox
        x: card.x
        y: card.y
        width: root.shown ? card.width : 0
        height: root.shown ? card.height : 0
    }

    Card {
        id: card

        property bool mounted: false
        property real reveal: root.shown && mounted ? 1 : 0

        x: 0
        y: (root.fromBottom ? root.height - height - root.shadowMargin - 4 : 6) + (1 - reveal) * (root.fromBottom ? 12 : -10)
        width: root.cardWidth
        height: Math.min(column.implicitHeight, root.contentLimit) + Theme.padding * 2
        opacity: reveal
        scale: 0.94 + 0.06 * reveal
        transformOrigin: root.fromBottom ? Item.Bottom : Item.Top

        Component.onCompleted: mounted = true

        Behavior on reveal {
            NumberAnimation {
                duration: root.shown ? (Theme.look.motion === "snap" ? 120 : 210) : (Theme.look.motion === "snap" ? 90 : 150)
                easing.type: !root.shown ? Easing.InCubic : Theme.look.motion === "spring" ? Easing.OutBack : Easing.OutCubic
                easing.overshoot: 0.85
            }
        }

        Behavior on height {
            enabled: card.reveal > 0
            NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic }
        }

        Item {
            anchors.fill: parent
            clip: true

            Column {
                id: column
                x: Theme.padding
                y: Theme.padding
                width: parent.width - Theme.padding * 2
                spacing: root.contentSpacing
                focus: true
                Keys.onEscapePressed: Shell.active = ""
            }
        }
    }
}
