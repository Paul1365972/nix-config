import QtQuick
import QtQuick.Layouts
import qs.components
import qs.theme

Clickable {
    id: root

    required property string icon
    required property string label
    property string detail
    property string statusIcon

    Layout.fillWidth: true
    implicitHeight: 44
    radius: Theme.radiusSmall
    highlightColor: Theme.surfaceHigh

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Icon {
            name: root.icon
            size: 18
            color: root.highlighted ? Theme.accentInk : Theme.text
        }

        Txt {
            Layout.fillWidth: true
            text: root.label
            font.weight: root.highlighted ? Font.DemiBold : Font.Normal
        }

        Icon {
            visible: name !== ""
            name: root.statusIcon
            size: 15
            color: Theme.textFaint
        }

        Txt {
            visible: text !== ""
            text: root.detail
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }
}
