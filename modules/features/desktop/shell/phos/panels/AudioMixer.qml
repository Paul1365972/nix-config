pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    property bool includeEqualizer: true
    signal equalizerRequested

    readonly property list<PwNode> playbackStreams: Pipewire.nodes.values.filter(node => node.isSink && node.isStream && node.audio)
    readonly property var streams: playbackStreams.filter(node => node.ready && node.properties["node.link-group"] === undefined)

    PwObjectTracker {
        objects: root.playbackStreams
    }

    spacing: 12

    ToggleTile {
        visible: root.includeEqualizer
        enabled: Equalizer.outputKey !== ""
        icon: "equalizer"
        label: "Equalizer"
        detail: Equalizer.summary
        active: Equalizer.enabled
        expandable: true
        onClicked: Equalizer.setEnabled(!Equalizer.enabled)
        onExpand: root.equalizerRequested()
    }

    Txt {
        visible: !Audio.outputs.length && !Audio.inputs.length && !root.streams.length
        text: "No audio devices available"
        color: Theme.textMuted
    }

    DeviceSection {
        title: "Output"
        devices: Audio.outputs
        current: Audio.sink
        onChosen: node => Pipewire.preferredDefaultAudioSink = node
    }

    DeviceSection {
        title: "Input"
        devices: Audio.inputs
        current: Audio.source
        onChosen: node => Pipewire.preferredDefaultAudioSource = node
    }

    LevelSlider {
        Layout.fillWidth: true
        visible: Boolean(Audio.source?.audio)
        label: "Microphone"
        icon: muted ? "mic_off" : "mic"
        muted: Audio.microphoneMuted
        value: Audio.microphoneVolume
        onMoved: level => Audio.setMicrophoneVolume(level)
        onIconClicked: Audio.toggleMicrophone()
    }

    ColumnLayout {
        visible: root.streams.length > 0
        Layout.fillWidth: true
        spacing: 6

        SectionLabel { text: "Apps" }

        Repeater {
            model: ScriptModel { values: root.streams }

            RowLayout {
                id: stream

                required property PwNode modelData
                readonly property string appName: modelData.properties["application.name"] || modelData.description || modelData.name

                Layout.fillWidth: true
                spacing: 10

                AppIcon {
                    size: 22
                    icon: stream.modelData.properties["application.icon-name"] ?? ""
                    application: stream.appName.toLowerCase()
                    fallback: "music_note"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Txt {
                        Layout.fillWidth: true
                        text: stream.appName
                        font.pixelSize: Theme.fontSmall
                    }

                    LevelSlider {
                        Layout.fillWidth: true
                        label: stream.appName
                        icon: stream.modelData.audio.muted ? "volume_off" : "volume_up"
                        muted: stream.modelData.audio.muted
                        value: stream.modelData.audio.volume
                        onMoved: value => stream.modelData.audio.volume = value
                        onIconClicked: stream.modelData.audio.muted = !stream.modelData.audio.muted
                    }
                }
            }
        }
    }

    component SectionLabel: Txt {
        Layout.leftMargin: 2
        Layout.bottomMargin: 2
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    component DeviceSection: ColumnLayout {
        id: section

        required property string title
        required property var devices
        required property PwNode current

        signal chosen(PwNode node)

        visible: devices.length > 0
        Layout.fillWidth: true
        spacing: 4

        SectionLabel { text: section.title }

        Repeater {
            model: ScriptModel {
                values: section.devices
            }

            DeviceRow {
                required property PwNode modelData

                label: Audio.deviceName(modelData)
                icon: Audio.deviceIcon(modelData)
                detail: Audio.deviceDetail(modelData)
                highlighted: modelData === section.current
                onClicked: section.chosen(modelData)
            }
        }
    }
}
