pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components
import "Widgets.js" as Widgets

Item {
    id: root

    required property ShellScreen screen
    property bool editMode: false
    property bool animated: true

    readonly property bool isHiganArt: !Wallpapers.usingImage || Wallpapers.path.endsWith("/higan.jpg")

    function peersFor(skipId: string): var {
        return Object.entries(Look.widgets).filter(([id, placement]) => id !== skipId && placement.visible).map(([id, placement]) => placement);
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

    Visualizer {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: (Look.dock ? 58 : 14) + Theme.dockLift }
        height: Math.round(root.height * 0.22)
        animated: root.animated && !root.editMode
        visible: Theme.look.key === "sekaipop"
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
            model: Widgets.list

            WidgetHost {
                sceneWidth: root.width
                sceneHeight: root.height
                editMode: root.editMode
                peerRects: root.peersFor(modelData.id)
            }
        }
    }
}
