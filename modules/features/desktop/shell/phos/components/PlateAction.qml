import QtQuick
import qs.theme

Clickable {
    id: root

    required property color ink
    property string icon
    property string label

    implicitWidth: row.implicitWidth + 20
    implicitHeight: 28
    restColor: Qt.alpha(ink, 0.12)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 5

        Icon {
            visible: root.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 15
            color: root.ink
        }

        Txt {
            visible: root.label !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.ink
            font.pixelSize: Theme.fontSmall
            font.weight: Font.Bold
        }
    }
}
