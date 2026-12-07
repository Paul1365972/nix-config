pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    property bool naming: false

    readonly property bool custom: Equalizer.presetIndex < 0
    readonly property string status: {
        if (Equalizer.outputKey === "")
            return "No audio output";
        if (!Equalizer.enabled)
            return "Off, audio passes untouched";
        if (!Equalizer.engaged)
            return "Waiting for PipeWire";
        if (Equalizer.bypassed)
            return "Bypassed to compare";
        return Equalizer.headroom > 0 ? `Preamp −${Equalizer.headroom.toFixed(1)} dB keeps peaks clean` : "Flat";
    }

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

        Segmented {
            enabled: Equalizer.outputKey !== ""
            opacity: enabled ? 1 : 0.45
            options: [{ key: "off", label: "Off" }, { key: "on", label: "On" }]
            currentKey: Equalizer.enabled ? "on" : "off"
            onSelected: key => Equalizer.setEnabled(key === "on")
        }
    }

    Box {
        width: parent.width
        height: 204
        color: Theme.surfaceHigh
        border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
        border.color: Theme.frame

        EqualizerCurve {
            anchors { fill: parent; leftMargin: 4; rightMargin: 4 }
            gains: Equalizer.gains
            muted: !Equalizer.enabled || Equalizer.bypassed
            onMoved: (index, gain) => Equalizer.preview(index, gain)
            onSettled: Equalizer.commit()
        }
    }

    Flow {
        width: parent.width
        spacing: 6

        Repeater {
            model: Equalizer.presets

            Chip {
                required property var modelData
                required property int index

                implicitHeight: 30
                label: modelData.name
                highlighted: index === Equalizer.presetIndex
                onClicked: Equalizer.apply(modelData.gains)
            }
        }

        Chip {
            visible: root.custom && !root.naming
            implicitHeight: 30
            icon: "add"
            label: "Save"
            onClicked: root.naming = true
        }

        Chip {
            visible: Equalizer.presetIsOwn
            implicitHeight: 30
            icon: "delete"
            label: "Delete"
            onClicked: Equalizer.forget(Equalizer.presets[Equalizer.presetIndex].name)
        }
    }

    Field {
        visible: root.custom && root.naming
        width: parent.width
        implicitHeight: 38
        icon: "bookmark_add"
        placeholder: "Name this curve, then press Enter"
        onAccepted: name => {
            Equalizer.save(name);
            text = "";
            root.naming = false;
        }
    }

    RowLayout {
        width: parent.width
        spacing: 10

        Chip {
            enabled: Equalizer.enabled
            implicitHeight: 30
            icon: "compare_arrows"
            label: "Bypass"
            highlighted: Equalizer.bypassed
            onClicked: Equalizer.bypassed = !Equalizer.bypassed
        }

        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            text: root.status
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }
}
