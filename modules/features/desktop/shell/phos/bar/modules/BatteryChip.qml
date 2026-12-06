import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    panelName: "battery"

    readonly property real fixedPctWidth: Math.ceil(pctMetrics.advanceWidth)
    readonly property color fgColor: highlighted ? Theme.accentText : Theme.barText
    readonly property color iconTint: highlighted
        ? Theme.accentText
        : (Power.percent < 15 && !Power.charging ? Theme.error : Theme.accent)

    implicitWidth: fixedPctWidth + 38

    TextMetrics {
        id: pctMetrics
        text: "100%"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.Bold
    }

    RowLayout {
        anchors.centerIn: parent
        spacing: 4

        Icon {
            name: Power.icon
            size: 17
            color: root.iconTint
        }

        Txt {
            Layout.preferredWidth: root.fixedPctWidth
            horizontalAlignment: Text.AlignRight
            text: Power.hasBattery ? `${Power.percent}%` : "AC"
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.Bold
            color: root.fgColor
        }
    }
}
