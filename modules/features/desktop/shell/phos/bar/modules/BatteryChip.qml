import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    readonly property real percentWidth: Math.ceil(percentMetrics.advanceWidth)
    readonly property real drawWidth: Math.ceil(drawMetrics.advanceWidth)
    readonly property color fgColor: highlighted ? Theme.accentText : Theme.barText
    readonly property color iconTint: highlighted
        ? Theme.accentText
        : (Power.percent < 15 && !Power.charging ? Theme.error : Theme.accent)

    implicitWidth: row.implicitWidth + (options.percent || options.draw || pillFrame ? 17 : 11)

    TextMetrics {
        id: percentMetrics
        text: "100%"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.Bold
    }

    TextMetrics {
        id: drawMetrics
        text: "188 W"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.DemiBold
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4

        Icon {
            name: Power.icon
            size: 17
            color: root.iconTint
        }

        Txt {
            visible: root.options.percent
            Layout.preferredWidth: root.percentWidth
            horizontalAlignment: Text.AlignRight
            text: Power.hasBattery ? `${Power.percent}%` : "AC"
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.Bold
            color: root.fgColor
        }

        Txt {
            visible: root.options.draw
            Layout.preferredWidth: root.drawWidth
            horizontalAlignment: Text.AlignRight
            text: `${Math.round(Power.drawWatts)} W`
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.DemiBold
            color: root.highlighted ? Theme.accentText : Theme.barMuted
        }
    }
}
