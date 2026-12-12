import QtQuick
import QtQuick.Controls as Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components
import "Panels.js" as Panels

PanelWindow {
    id: root

    readonly property var requested: Panels.list.find(panel => panel.name === Shell.active)
    readonly property Popout panel: loader.item as Popout
    readonly property bool opened: Boolean(requested)
    readonly property bool bottom: Theme.barBottom
    readonly property int inset: Theme.hardShadow + 6
    readonly property int targetWidth: Math.min(panel?.cardWidth ?? 380, Math.max(1, width - 2 * inset - 8))
    readonly property real origin: {
        const anchor = panel?.anchorItem;
        if (!anchor)
            return width / 2;
        let x = anchor.width / 2;
        for (let item = anchor; item; item = item.parent)
            x += item.x;
        return x;
    }

    property real reveal: opened ? 1 : 0
    readonly property bool moving: reveal > 0 && Theme.animate

    screen: Shell.screen
    visible: opened || reveal > 0
    anchors { left: true; right: true; top: !bottom; bottom: bottom }
    implicitHeight: Math.ceil(card.height) + 2 * inset
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    mask: Region { item: hitbox }
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "phos-panel"
    WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    onRequestedChanged: {
        if (requested)
            loader.source = Qt.resolvedUrl(requested.component + ".qml");
        else if (!reveal)
            loader.source = "";
    }
    onRevealChanged: {
        if (!reveal && !requested)
            loader.source = "";
    }

    Behavior on reveal {
        NumberAnimation {
            duration: root.opened ? Theme.duration : Theme.durationFast
            easing.type: root.opened ? Theme.enterCurve : Easing.InCubic
            easing.overshoot: 0.9
        }
    }

    HyprlandFocusGrab {
        active: root.opened
        windows: [root, root.panel?.barWindow].filter(Boolean)
        onCleared: {
            if (root.opened)
                Shell.close();
        }
    }

    Item {
        id: hitbox
        x: card.x
        y: card.y
        width: root.opened ? card.width : 0
        height: root.opened ? card.height : 0
    }

    Card {
        id: card

        x: Math.round(Math.max(root.inset, Math.min(root.width - width - root.inset, root.origin - width / 2)))
        y: root.inset + (1 - root.reveal) * (root.bottom ? 12 : -12)
        width: root.targetWidth
        height: Math.min(loader.implicitHeight, root.panel?.contentLimit ?? 0) + 2 * Theme.padding
        opacity: root.reveal
        transform: Scale {
            origin.x: Math.max(0, Math.min(card.width, root.origin - card.x))
            origin.y: root.bottom ? card.height : 0
            xScale: 1 - (1 - root.reveal) * (Theme.precise ? 0 : Theme.spring ? 0.22 : 0.08)
            yScale: 1 - (1 - root.reveal) * (Theme.precise ? 0.7 : 0.16)
        }

        Behavior on x { enabled: root.moving; NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
        Behavior on width { enabled: root.moving; NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
        Behavior on height { enabled: root.moving; NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }

        Flickable {
            id: scroll
            anchors.fill: parent
            anchors.margins: Theme.padding
            clip: true
            focus: true
            contentHeight: loader.implicitHeight
            interactive: contentHeight > height + 1
            boundsBehavior: Flickable.StopAtBounds
            Controls.ScrollBar.vertical: Controls.ScrollBar {}

            Loader {
                id: loader
                width: scroll.width
                focus: true
                onLoaded: {
                    scroll.contentY = 0;
                    enter.restart();
                }
                NumberAnimation {
                    id: enter
                    target: loader
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Theme.durationFast
                }
            }
        }
    }
}
