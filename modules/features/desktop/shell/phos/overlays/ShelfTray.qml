pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components
import "../services/Paths.js" as Paths

PanelWindow {
    id: root

    readonly property int cardWidth: 272
    readonly property int shadowMargin: Theme.hardShadow + 4
    readonly property bool shown: Shelf.open || peeking || catcher.containsDrag

    property bool peeking: false
    property var aimed: null

    function dismiss(): void {
        Shelf.open = false;
        peeking = false;
    }

    screen: Shell.focusedScreen
    anchors { top: true; bottom: true; right: true }
    implicitWidth: cardWidth + shadowMargin + 8
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region { item: root.shown ? card : strip }
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "phos-overlay-shelf"

    Timer {
        id: peekTimer
        interval: 220
        onTriggered: root.peeking = true
    }

    Timer {
        id: hideTimer
        interval: 500
        onTriggered: root.peeking = false
    }

    Item {
        id: strip
        anchors { top: parent.top; bottom: parent.bottom; right: parent.right; topMargin: Theme.barReach; bottomMargin: Theme.barReach }
        width: 3

        MouseArea {
            anchors.fill: parent
            enabled: Shelf.count > 0
            hoverEnabled: true
            onEntered: peekTimer.restart()
            onExited: peekTimer.stop()
        }

        Rectangle {
            visible: Shelf.count > 0 && !root.shown
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 72
            radius: Theme.radiusFull
            color: Theme.accent
        }
    }

    Card {
        id: card

        property real reveal: root.shown ? 1 : 0

        visible: reveal > 0
        x: (1 - reveal) * 36
        y: Math.round((parent.height - height) / 2)
        width: root.cardWidth
        height: (content.item?.implicitHeight ?? 0) + Theme.padding * 2
        opacity: reveal
        border.color: catcher.containsDrag && root.aimed === null ? Theme.accent : Theme.frame

        Behavior on reveal { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }

        HoverHandler {
            onHoveredChanged: {
                if (hovered)
                    hideTimer.stop();
                else if (root.peeking)
                    hideTimer.restart();
            }
        }

        Loader {
            id: content
            x: Theme.padding
            y: Theme.padding
            width: parent.width - Theme.padding * 2
            active: card.visible
            sourceComponent: ShelfContent {
                tray: root
            }
        }
    }

    DropArea {
        id: catcher

        function aim(drag: var): void {
            root.aimed = content.item?.deviceAt(catcher, drag.x, drag.y) ?? null;
        }

        anchors.fill: parent
        keys: ["text/uri-list"]
        onEntered: drag => aim(drag)
        onPositionChanged: drag => aim(drag)
        onExited: root.aimed = null
        onDropped: drop => {
            if (!drop.hasUrls)
                return;
            if (root.aimed)
                Shelf.send(root.aimed, Array.from(drop.urls, Paths.fromUrl));
            else
                Shelf.park(drop.urls);
            drop.accept(Qt.CopyAction);
            root.aimed = null;
            root.peeking = true;
        }
    }
}
