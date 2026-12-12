pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services

Item {
    id: root

    property bool animated: true
    property Loader displayed: front
    readonly property Loader incoming: displayed === front ? back : front
    readonly property bool imageShown: Boolean(displayed.item?.path)

    function show(path: string): void {
        const next = incoming;
        next.source = "";
        if ((displayed.item?.path ?? "") === path) {
            Wallpapers.resolved(path, true);
            return;
        }
        const cut = path === "" || Theme.reducedMotion;
        const motion = cut ? "cut" : Theme.look.wallpaperTransition;
        next.setSource(Qt.resolvedUrl("WallpaperPane.qml"), {
            path: path, motion: motion, beam: Theme.accent,
            preview: Wallpapers.previewing,
            playing: Qt.binding(() => root.animated)
        });
    }

    function settle(): void {
        const pane = incoming.item;
        if (!pane || pane.path !== Wallpapers.shownPath)
            return;
        if (pane.failed) {
            Wallpapers.resolved(pane.path, false);
            incoming.source = "";
        } else if (pane.settled) {
            Wallpapers.resolved(pane.path, true);
            const old = displayed;
            displayed = incoming;
            old.source = "";
        }
    }

    Component.onCompleted: show(Wallpapers.shownPath)

    Connections {
        target: Wallpapers
        function onShownPathChanged(): void { root.show(Wallpapers.shownPath); }
    }

    component Layer: Loader {
        id: slot
        anchors.fill: parent
        z: root.displayed === slot ? 0 : 1
        onLoaded: Qt.callLater(root.settle)

        Connections {
            target: slot.item
            function onSettledChanged(): void { Qt.callLater(root.settle); }
            function onFailedChanged(): void { Qt.callLater(root.settle); }
        }
    }

    Layer { id: front }
    Layer { id: back }
}
