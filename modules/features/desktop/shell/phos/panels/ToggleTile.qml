import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

Clickable {
    id: root

    property string icon
    property string label
    property string detail
    property bool active: false
    property bool expandable: false

    signal expand

    keyboard: true
    Accessible.name: label + " " + detail
    Layout.fillWidth: true
    radius: Theme.radius
    pill: Theme.morphPill && active
    highlighted: active && Theme.spring
    restColor: active ? Qt.tint(Theme.surfaceHigh, Qt.alpha(Theme.accentInk, 0.12)) : Theme.surfaceHigh
    tactileShadow: Theme.hardShadow > 0
    showBorder: Theme.borderWidth > 1
    implicitHeight: 56

    RowLayout {
        anchors { fill: parent; leftMargin: 14; rightMargin: root.expandable ? 4 : 14 }
        spacing: 8

        Icon {
            name: root.icon
            filled: root.active
            size: 22
            color: root.highlighted ? Theme.accentText : root.active ? Theme.accentInk : Theme.text
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Txt {
                Layout.fillWidth: true
                text: root.label
                font.weight: Font.Medium
                color: root.highlighted ? Theme.accentText : root.active ? Theme.accentInk : Theme.text
            }

            Txt {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.detail
                font.pixelSize: Theme.fontSmall
                color: root.highlighted ? Qt.alpha(Theme.accentText, 0.78) : Theme.textMuted
            }
        }

        IconButton {
            visible: root.expandable
            icon: "chevron_right"
            keyboard: true
            Accessible.name: root.label + " settings"
            iconColor: root.highlighted ? Theme.accentText : Theme.textMuted
            onClicked: root.expand()
        }
    }
}
