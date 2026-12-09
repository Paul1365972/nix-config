import QtQuick
import QtQuick.Layouts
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

    RowLayout {
        id: row
        anchors.centerIn: parent
        width: Math.min(implicitWidth, root.width - 24)
        spacing: 6

        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: 16
            color: root.ink
        }

        Txt {
            visible: root.label !== ""
            Layout.fillWidth: true
            Layout.preferredWidth: Math.ceil(implicitWidth)
            Layout.maximumWidth: Math.ceil(implicitWidth)
            text: root.label
            color: root.ink
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
        }
    }
}
