pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.theme
import qs.components

Row {
    id: root

    required property QsWindow window

    spacing: 2

    Repeater {
        model: SystemTray.items

        Clickable {
            id: entry

            required property SystemTrayItem modelData

            width: 30
            height: 30
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) {
                    modelData.activate();
                } else if (modelData.hasMenu) {
                    const position = root.window.contentItem.mapFromItem(entry, 0, entry.height + 6);
                    modelData.display(root.window, position.x, position.y);
                }
            }
            onWheel: wheel => modelData.scroll(wheel.angleDelta.y, false)

            IconImage {
                anchors.centerIn: parent
                implicitSize: 17
                source: entry.modelData.icon
                asynchronous: true
            }
        }
    }
}
