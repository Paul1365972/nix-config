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

    spacing: 6

    Txt {
        text: "Output"
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    Repeater {
        model: Audio.sinks

        Clickable {
            id: sink

            required property PwNode modelData
            readonly property bool current: modelData === Audio.sink

            Layout.fillWidth: true
            implicitHeight: 42
            radius: Theme.radiusSmall
            highlighted: current
            highlightColor: Theme.surfaceHigh
            onClicked: Pipewire.preferredDefaultAudioSink = modelData

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10

                Icon {
                    name: sink.modelData.description.toLowerCase().includes("hdmi") ? "tv" : sink.modelData.description.toLowerCase().includes("headphone") ? "headphones" : "speaker"
                    size: 18
                    color: sink.current ? Theme.accent : Theme.text
                }

                Txt {
                    Layout.fillWidth: true
                    text: sink.modelData.description || sink.modelData.name
                }
            }
        }
    }

    Txt {
        visible: Audio.streams.length > 0
        text: "Apps"
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    Repeater {
        model: Audio.streams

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
