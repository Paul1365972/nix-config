import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

BarModule {
    id: root

    property string icon: slot.module.icon
    property string text
    property string widestText: text
    property color tint: Theme.barText
    property bool spinning: false

    readonly property real textWidth: Math.ceil(metrics.advanceWidth)

    implicitWidth: textWidth + 36

    TextMetrics {
        id: metrics
        text: root.widestText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.Bold
    }

    RowLayout {
        anchors.centerIn: parent
        spacing: 5

        BusyIcon {
            name: root.icon
            size: 16
            busy: root.spinning
            color: root.highlighted ? Theme.accentText : root.tint
        }

        Txt {
            Layout.preferredWidth: root.textWidth
            horizontalAlignment: Text.AlignHCenter
            text: root.text
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.Bold
            color: root.highlighted ? Theme.accentText : Theme.barText
        }
    }
}
