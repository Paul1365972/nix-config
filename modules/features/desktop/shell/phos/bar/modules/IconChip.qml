import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components
import ".."

BarModule {
    id: root

    property string icon: ""
    property string label: ""
    property string inkOverride: ""

    readonly property color glyphColor: highlighted
        ? Theme.accentText
        : (inkOverride !== "" ? inkOverride : Theme.barText)

    implicitWidth: label !== "" ? row.implicitWidth + 16 : (pillFrame ? 34 : 28)

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        Icon {
            name: root.icon
            size: 17
            filled: root.highlighted
            color: root.glyphColor
        }

        Txt {
            visible: root.label !== ""
            text: root.label
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.Bold
            color: root.glyphColor
        }
    }
}
