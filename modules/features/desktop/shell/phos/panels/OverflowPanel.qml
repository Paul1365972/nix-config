pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services
import qs.components
import qs.bar

Popout {
    id: root

    readonly property var modules: Bars.overflow(screen)
    readonly property real stripInset: Theme.barShell === "pills" ? 0 : 8

    name: Bars.overflowSurface
    cardWidth: 340

    Box {
        width: parent.width
        height: strip.implicitHeight + root.stripInset * 2
        radius: Theme.radius
        color: Theme.barShell === "pills" ? "transparent" : Theme.barSurface
        border.width: Theme.barShell === "pills" ? 0 : Theme.borderWidth
        border.color: Theme.barFrame

        Flow {
            id: strip
            x: root.stripInset
            y: root.stripInset
            width: parent.width - root.stripInset * 2
            spacing: 6

            Repeater {
                model: root.modules

                BarSlot {
                    screen: root.screen
                    barWindow: root.barWindow
                    preview: false
                    registers: false
                    elasticWidth: 200
                }
            }
        }
    }
}
