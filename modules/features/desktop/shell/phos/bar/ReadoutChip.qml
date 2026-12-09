import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

BarModule {
    id: root

    property string icon: slot.module.icon
    property string text
    property string template: text.replace(/\d/g, "0")
    property color tint: Theme.barText
    property bool spinning: false

    implicitWidth: row.implicitWidth + padding * 2

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        BusyIcon {
            name: root.icon
            size: 16
            busy: root.spinning
            color: root.highlighted ? Theme.accentText : root.tint
        }

        Readout {
            text: root.text
            template: root.template
            color: root.highlighted ? Theme.accentText : Theme.barText
        }
    }
}
