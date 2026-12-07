pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    readonly property var shownKinds: Privacy.active ? Privacy.activeKinds : ["microphone"]
    readonly property color alarm: highlighted ? Theme.accentText : Theme.error

    shown: Privacy.active || !interactive
    implicitWidth: row.implicitWidth + (face === "named" ? 18 : 14)
    chipBorder: Theme.look.comicChips

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        Repeater {
            model: root.shownKinds

            Icon {
                required property string modelData

                name: Privacy.kinds[modelData].icon
                size: 16
                filled: true
                color: root.alarm
            }
        }

        Txt {
            visible: root.face === "named"
            Layout.maximumWidth: 120
            text: Privacy.active ? Privacy.summary : "Privacy"
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.DemiBold
            color: root.highlighted ? Theme.accentText : Theme.barText
        }
    }
}
