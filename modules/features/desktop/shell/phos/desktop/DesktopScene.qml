pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components
import "widgets"

Item {
    id: root

    required property ShellScreen screen
    property bool editMode: false
    property bool animated: true
    property real sceneScale: 1

    readonly property bool isHiganArt: !Wallpapers.usingImage || Wallpapers.path.endsWith("/higan.jpg")
    readonly property var layoutMap: DesktopLayout.widgetsFor(Theme.rice.key)

    function peersFor(skipId: string): var {
        const list = [];
        for (const item of DesktopLayout.widgetCatalog) {
            if (item.id === skipId)
                continue;
            const r = layoutMap[item.id];
            if (r && r.visible)
                list.push({ x: r.x, y: r.y, width: r.width, height: r.height });
        }
        return list;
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
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: Theme.rice.dock ? 58 : 14 }
        height: Math.round(root.height * 0.22)
        animated: root.animated && !root.editMode
        visible: Theme.rice.key === "sekaipop"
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

        WidgetHost {
            widgetId: "weather"
            widgetLabel: "Weather"
            sceneWidth: root.width
            sceneHeight: root.height
            editMode: root.editMode
            peerRects: root.peersFor("weather")
            WeatherWidget {}
        }

        WidgetHost {
            widgetId: "calendar"
            widgetLabel: "Calendar"
            sceneWidth: root.width
            sceneHeight: root.height
            editMode: root.editMode
            peerRects: root.peersFor("calendar")
            CalendarWidget {}
        }

        WidgetHost {
            widgetId: "palette"
            widgetLabel: "Palette"
            sceneWidth: root.width
            sceneHeight: root.height
            editMode: root.editMode
            peerRects: root.peersFor("palette")
            PaletteWidget {}
        }

        WidgetHost {
            widgetId: "user"
            widgetLabel: "Profile"
            sceneWidth: root.width
            sceneHeight: root.height
            editMode: root.editMode
            peerRects: root.peersFor("user")
            UserCardWidget {}
        }

        WidgetHost {
            widgetId: "clock"
            widgetLabel: "Flip Clock"
            sceneWidth: root.width
            sceneHeight: root.height
            editMode: root.editMode
            peerRects: root.peersFor("clock")
            ClockWidget {}
        }

        WidgetHost {
            widgetId: "todo"
            widgetLabel: "To-Do"
            sceneWidth: root.width
            sceneHeight: root.height
            editMode: root.editMode
            peerRects: root.peersFor("todo")
            TodoWidget {}
        }

        WidgetHost {
            widgetId: "plainClock"
            widgetLabel: "Clock"
            sceneWidth: root.width
            sceneHeight: root.height
            editMode: root.editMode
            peerRects: root.peersFor("plainClock")
            PlainClockWidget {}
        }
    }
}
