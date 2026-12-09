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

    readonly property bool isHiganArt: !Wallpapers.usingImage || Wallpapers.shownPath.endsWith("/higan.jpg")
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

    WallpaperLayer {
        anchors.fill: parent
        screen: root.screen
        animated: root.animated && !root.editMode
    }

    Backdrop {
        anchors.fill: parent
        pictured: Wallpapers.usingImage
        allowOverlayEffects: root.isHiganArt
        animated: root.animated && !root.editMode
    }

    Item {
        id: widgetLayer
        anchors.fill: parent
        opacity: Theme.switching ? 0 : 1

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.switching ? 90 : 160
                easing.type: Easing.OutCubic
            }
        }

        Repeater {
            id: hosts
            model: Widgets.list

            WidgetHost {
                scene: root
            }
        }
    }
}
