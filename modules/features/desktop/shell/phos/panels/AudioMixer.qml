pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    readonly property list<PwNode> sinks: Pipewire.nodes.values.filter(node => node.isSink && !node.isStream && node.audio && node.name !== Equalizer.nodeName)
    readonly property list<PwNode> streams: Pipewire.nodes.values.filter(node => node.isSink && node.isStream && node.audio)

    PwObjectTracker {
        objects: [...root.sinks, ...root.streams]
    }

    spacing: 6

    Txt {
        text: "Output"
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    Repeater {
        model: root.sinks

        DeviceRow {
            required property PwNode modelData

            label: modelData.description || modelData.name
            icon: "speaker"
            highlighted: modelData === Audio.sink
            onClicked: Pipewire.preferredDefaultAudioSink = modelData
        }
    }

    Txt {
        visible: root.streams.length > 0
        text: "Apps"
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    Repeater {
        model: root.streams

        RowLayout {
            id: stream

            required property PwNode modelData
            readonly property string appName: modelData.properties["application.name"] ?? modelData.description ?? modelData.name

            Layout.fillWidth: true
            spacing: 10

            IconImage {
                implicitSize: 22
                source: Quickshell.iconPath(stream.modelData.properties["application.icon-name"] ?? stream.appName.toLowerCase(), "audio-x-generic")
            }

            LevelSlider {
                Layout.fillWidth: true
                implicitHeight: 34
                icon: stream.modelData.audio.muted ? "volume_off" : "volume_up"
                muted: stream.modelData.audio.muted
                value: stream.modelData.audio.volume
                onMoved: value => stream.modelData.audio.volume = value
                onIconClicked: stream.modelData.audio.muted = !stream.modelData.audio.muted
            }
        }
    }
}
