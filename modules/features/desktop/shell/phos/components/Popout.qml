import QtQuick
import QtQuick.Effects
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

    readonly property bool open: Panels.popout === name && Panels.popoutScreen === barWindow.screen.name
    readonly property int shadowPadding: 24
    property real anchorCenter: 0

    screen: barWindow.screen
    visible: false
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: card.height + shadowPadding * 2
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    mask: Region {
        item: card
    }
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: `phos-${name}`
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    onOpenChanged: {
        if (open) {
            anchorCenter = anchorItem.mapToItem(null, anchorItem.width / 2, 0).x;
            visible = true;
            column.forceActiveFocus();
        } else {
            hide.restart();
        }
    }

    Timer {
        id: hide

        interval: Theme.duration
        onTriggered: {
            if (!root.open)
                root.visible = false;
        }
    }

    HyprlandFocusGrab {
        active: root.open
        windows: [root, root.barWindow]
        onCleared: {
            if (root.open)
                Panels.popout = "";
        }
    }

    Box {
        id: card

        x: Math.max(8, Math.min(root.width - width - 8, root.anchorCenter - width / 2))
        y: 6 + (root.open ? 0 : -10)
        width: root.cardWidth
        height: column.implicitHeight + Theme.padding * 2
        radius: Theme.radiusLarge
        color: Theme.panel
        border.width: 1
        border.color: Qt.alpha(Theme.outline, 0.9)
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.96
        transformOrigin: Item.Top
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowBlur: 0.9
            shadowVerticalOffset: 6
            shadowColor: Qt.alpha("#000000", Theme.dark ? 0.5 : 0.18)
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Easing.OutBack
                easing.overshoot: 1.2
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Easing.OutCubic
            }
        }

        Column {
            id: column

            x: Theme.padding
            y: Theme.padding
            width: parent.width - Theme.padding * 2
            spacing: Theme.spacing + 4
            focus: true
            Keys.onEscapePressed: Panels.popout = ""
        }
    }
}
