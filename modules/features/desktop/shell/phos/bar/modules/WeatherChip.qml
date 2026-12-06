import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    panelName: "weather"

    readonly property real fixedTempWidth: Math.ceil(tempMetrics.advanceWidth)
    readonly property color glyphColor: highlighted ? Theme.accentText : Theme.accent
    readonly property color textColor: highlighted ? Theme.accentText : Theme.barText

    implicitWidth: fixedTempWidth + 36

    TextMetrics {
        id: tempMetrics
        text: "-88°"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.Bold
    }

    RowLayout {
        anchors.centerIn: parent
        spacing: 5

        Icon {
            name: Weather.ready ? Weather.icon : "partly_cloudy_day"
            size: 16
            color: root.glyphColor
        }

        Txt {
            Layout.preferredWidth: root.fixedTempWidth
            horizontalAlignment: Text.AlignRight
            text: Weather.ready ? `${Math.round(Weather.temperature)}°` : "--°"
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.Bold
            color: root.textColor
        }
    }
}
