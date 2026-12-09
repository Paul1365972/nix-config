import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    name: "equalizer"
    cardWidth: 440

    RowLayout {
        width: parent.width
        spacing: 10

        Icon {
            name: "equalizer"
            size: 24
            color: Equalizer.engaged && !Equalizer.bypassed ? Theme.accentInk : Theme.textMuted
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: -1

            Txt {
                Layout.fillWidth: true
                text: "Equalizer"
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
            }

            Txt {
                Layout.fillWidth: true
                text: Equalizer.outputLabel
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
            }
        }

        EqualizerSwitch {}
    }

    EqualizerControls {
        width: parent.width
    }
}
