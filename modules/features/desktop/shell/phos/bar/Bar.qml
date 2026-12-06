pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.panels

PanelWindow {
    id: bar

    property var anchorsMap: ({})

    function registerAnchor(name: string, item: Item): void {
        anchorsMap[name] = item;
    }

    function anchorFor(name: string): Item {
        return anchorsMap[name] ?? content;
    }

    anchors {
        top: !Theme.barBottom
        bottom: Theme.barBottom
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight + Theme.barInset + Theme.barShadow
    exclusiveZone: Theme.barExclusiveZone
    color: "transparent"
    WlrLayershell.namespace: "phos-bar"
    WlrLayershell.layer: WlrLayer.Top

    BarContent {
        id: content
        anchors { left: parent.left; right: parent.right }
        y: Theme.barBottom ? parent.height - height - Theme.barInset - Theme.barShadow : Theme.barInset
        height: Theme.barHeight
        screen: bar.screen
        barWindow: bar
        registerAnchor: bar.registerAnchor
        opacity: Theme.switching ? 0 : 1

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.switching ? 90 : 160
                easing.type: Easing.OutCubic
            }
        }
    }

    LazyLoader {
        active: Shell.isOpen("settings", bar.screen)
        QuickSettings { anchorItem: bar.anchorFor("settings"); barWindow: bar }
    }

    LazyLoader {
        active: Shell.isOpen("calendar", bar.screen)
        CalendarPanel { anchorItem: bar.anchorFor("calendar"); barWindow: bar }
    }

    LazyLoader {
        active: Shell.isOpen("media", bar.screen)
        MediaPanel { anchorItem: bar.anchorFor("media"); barWindow: bar }
    }

    LazyLoader {
        active: Shell.isOpen("voice", bar.screen)
        VoicePanel { anchorItem: bar.anchorFor("voice"); barWindow: bar }
    }

    LazyLoader {
        active: Shell.isOpen("battery", bar.screen)
        BatteryPanel { anchorItem: bar.anchorFor("battery"); barWindow: bar }
    }

    LazyLoader {
        active: Shell.isOpen("weather", bar.screen)
        WeatherPanel { anchorItem: bar.anchorFor("weather"); barWindow: bar }
    }

    IdleInhibitor {
        window: bar
        enabled: Shell.keepAwake
    }
}
