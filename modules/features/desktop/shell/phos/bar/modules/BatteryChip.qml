import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    readonly property bool labelled: options.percent || options.draw

    implicitWidth: labelled ? row.implicitWidth + padding * 2 : implicitHeight

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4

        Icon {
            name: Power.icon
            size: 17
            color: root.highlighted ? Theme.accentText : Power.percent < 15 && !Power.charging ? Theme.error : Theme.accent
        }

        Readout {
            visible: root.options.percent
            text: Power.hasBattery ? `${Power.percent}%` : "AC"
            color: root.highlighted ? Theme.accentText : Theme.barText
        }

        Readout {
            visible: root.options.draw
            text: `${Math.round(Power.drawWatts)} W`
            color: root.highlighted ? Theme.accentText : Theme.barMuted
            font.weight: Font.DemiBold
        }
    }
}
