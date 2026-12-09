pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

ColumnLayout {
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

    spacing: Theme.spacing + 4

    Box {
        Layout.fillWidth: true
        implicitHeight: 204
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

    GridLayout {
        Layout.fillWidth: true
        columns: 3
        columnSpacing: 6
        rowSpacing: 6
        uniformCellWidths: true

        Repeater {
            model: Equalizer.presets

            Chip {
                required property var modelData
                required property int index

                Layout.fillWidth: true
                implicitHeight: 30
                label: modelData.name
                highlighted: index === Equalizer.presetIndex
                onClicked: Equalizer.apply(modelData.gains)
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        Chip {
            enabled: Equalizer.enabled
            implicitHeight: 30
            icon: "compare_arrows"
            label: "Bypass"
            highlighted: Equalizer.bypassed
            onClicked: Equalizer.bypassed = !Equalizer.bypassed
        }

        Chip {
            visible: root.custom && !root.naming
            implicitHeight: 30
            icon: "bookmark_add"
            label: "Save"
            onClicked: {
                root.naming = true;
                nameField.input.forceActiveFocus();
            }
        }

        Chip {
            visible: Equalizer.presetIsOwn
            implicitHeight: 30
            icon: "delete"
            label: "Delete"
            onClicked: Equalizer.forget(Equalizer.presetName)
        }

        Txt {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            horizontalAlignment: Text.AlignRight
            text: root.status
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }

    Field {
        id: nameField

        visible: root.custom && root.naming
        Layout.fillWidth: true
        implicitHeight: 38
        icon: "bookmark_add"
        placeholder: "Name this curve, then press Enter"
        onAccepted: name => {
            Equalizer.save(name);
            text = "";
            root.naming = false;
        }
    }
}
