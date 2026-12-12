import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    Subscription { active: root.slot.live; onAdjust: delta => Weather.readers += delta }

    implicitWidth: row.implicitWidth + padding * 2

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        Icon {
            name: Weather.ready ? Weather.icon : "partly_cloudy_day"
            size: 16
            color: root.highlighted ? Theme.accentText : Theme.accent
        }

        Readout {
            text: Weather.ready ? `${Math.round(Weather.temperature)}°` : "--°"
            color: root.highlighted ? Theme.accentText : Theme.barText
        }
    }
}
