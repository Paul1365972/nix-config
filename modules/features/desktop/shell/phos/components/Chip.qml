import QtQuick
import qs.theme

Clickable {
    id: root

    property string icon
    property string label
    readonly property color ink: highlighted ? Theme.accentText : Theme.text

    implicitWidth: row.implicitWidth + 24
    implicitHeight: 34
    opacity: enabled ? 1 : 0.45
    restColor: Theme.surfaceHigh
    showBorder: Theme.borderWidth > 1

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Icon {
            visible: root.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 16
            color: root.ink
        }

        Txt {
            visible: root.label !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.ink
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
        }
    }
}
