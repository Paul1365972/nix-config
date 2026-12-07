pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services

PanelWindow {
    id: bar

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

    Component.onCompleted: Bars.setWindow(screen, bar)

    BarContent {
        id: content
        anchors { left: parent.left; right: parent.right }
        y: Theme.barBottom ? parent.height - height - Theme.barInset - Theme.barShadow : Theme.barInset
        height: Theme.barHeight
        screen: bar.screen
        barWindow: bar
        opacity: Theme.switching ? 0 : 1

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.switching ? 90 : 160
                easing.type: Easing.OutCubic
            }
        }
    }

    IdleInhibitor {
        window: bar
        enabled: Shell.keepAwake
    }
}
