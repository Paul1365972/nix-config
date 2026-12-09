pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    readonly property color alarm: highlighted ? Theme.accentText : Theme.error

    idle: !Privacy.active
    idleReason: "Appears while an app uses the camera, microphone or screen"
    implicitWidth: row.implicitWidth + padding * 2
    chipBorder: Theme.look.comicChips

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        Repeater {
            model: Privacy.activeKinds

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
            text: Privacy.summary
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.DemiBold
            color: root.highlighted ? Theme.accentText : Theme.barText
        }
    }
}
