pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components
import "SnapMath.js" as SnapMath
import "Widgets.js" as Widgets

Item {
    id: root

    required property ShellScreen screen
    property bool editMode: false
    property bool animated: true

    readonly property bool nativeBackdrop: !Wallpapers.usingImage || Wallpapers.shownPath === Wallpapers.directory + "/" + Theme.look.wallpaper
    readonly property var desk: SnapMath.desk(width, height, Theme.barReach, Theme.barBottom)

    function hostFor(id: string): WidgetHost {
        for (let index = 0; index < hosts.count; index++) {
            const host = hosts.itemAt(index) as WidgetHost;
            if (host?.widgetId === id)
                return host;
        }
        return null;
    }

    function peersFor(skipId: string): var {
        const rects = [];
        for (let index = 0; index < hosts.count; index++) {
            const host = hosts.itemAt(index) as WidgetHost;
            if (host && host.visible && host.widgetId !== skipId)
                rects.push(Qt.rect(host.x, host.y, host.width, host.height));
        }
        return rects;
    }

    clip: true

    Rectangle {
        anchors.fill: parent
        color: Theme.background
    }

    Backdrop {
        anchors.fill: parent
        pictured: wallpaper.imageShown
        allowOverlayEffects: root.nativeBackdrop
        animated: root.animated && !root.editMode
        z: wallpaper.imageShown ? 1 : 0
    }

    WallpaperLayer {
        id: wallpaper
        anchors.fill: parent
        animated: root.animated && !root.editMode
    }

    Item {
        id: widgetLayer
        z: 1
        anchors.fill: parent
        opacity: 1 - Theme.veil

        Repeater {
            id: hosts
            model: Widgets.list

            WidgetHost {
                scene: root
            }
        }
    }
}
