import QtQuick
import QtQuick.Layouts
import qs.theme

Clickable {
    id: root

    property string icon
    property string label
    property string detail
    property bool active: false
    property bool expandable: false

    signal expand

    radius: Theme.radius
    highlighted: active
    restColor: Theme.surfaceHigh
    implicitHeight: 60

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: root.expandable ? 4 : 14
        spacing: 12

        Icon {
            name: root.icon
            filled: root.active
            size: 22
            color: root.active ? Theme.onAccent : Theme.text
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Txt {
                Layout.fillWidth: true
                text: root.label
                font.weight: Font.Medium
                color: root.active ? Theme.onAccent : Theme.text
            }

            Txt {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.detail
                font.pixelSize: Theme.fontSmall
                color: root.active ? Qt.alpha(Theme.onAccent, 0.78) : Theme.textMuted
            }
        }

        IconButton {
            visible: root.expandable
            icon: "chevron_right"
            iconColor: root.active ? Theme.onAccent : Theme.textMuted
            onClicked: root.expand()
        }
    }
}
