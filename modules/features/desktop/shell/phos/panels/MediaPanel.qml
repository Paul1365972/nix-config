pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    readonly property MprisPlayer player: Media.player
    property var bars: []

    name: "media"
    cardWidth: 400

    Timer {
        interval: 1000
        repeat: true
        running: root.open && (root.player?.isPlaying ?? false)
        onTriggered: root.player?.positionChanged()
    }

    Process {
        running: root.open && (root.player?.isPlaying ?? false)
        command: ["sh", "-c", "printf '[general]\\nbars=32\\nframerate=60\\nautosens=1\\n[output]\\nmethod=raw\\nraw_target=/dev/stdout\\ndata_format=ascii\\nascii_max_range=100\\n[smoothing]\\nnoise_reduction=60\\n' | exec cava -p /dev/stdin"]
        stdout: SplitParser {
            onRead: line => root.bars = line.split(";").filter(part => part !== "").map(Number)
        }
        onRunningChanged: {
            if (!running)
                root.bars = [];
        }
    }

    ClippingRectangle {
        width: parent.width
        height: 200
        radius: Theme.radius
        color: Theme.surfaceHigh

        Image {
            id: art

            anchors.fill: parent
            source: root.player?.trackArtUrl ?? ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }

        MultiEffect {
            anchors.fill: parent
            source: art
            blurEnabled: true
            blur: 1
            blurMax: 48
            saturation: 0.2
            brightness: Theme.dark ? -0.25 : 0.1
            visible: art.status === Image.Ready
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            height: parent.height * 0.55
            spacing: 4
            opacity: 0.55

            Repeater {
                model: root.bars.length

                Rectangle {
                    required property int index

                    anchors.bottom: parent.bottom
                    width: (root.cardWidth - Theme.padding * 2 - 31 * 4) / 32
                    height: Math.max(3, parent.height * (root.bars[index] ?? 0) / 100)
                    radius: width / 2
                    color: Theme.accent
                }
            }
        }

        ClippingRectangle {
            anchors.centerIn: parent
            width: 150
            height: 150
            radius: Theme.radius
            color: Theme.surface

            Image {
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Icon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                name: "music_note"
                size: 56
                color: Theme.textFaint
            }
        }
    }

    ColumnLayout {
        width: parent.width
        spacing: 2

        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: root.player?.trackTitle || "Nothing playing"
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
        }

        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: [root.player?.trackArtist, root.player?.trackAlbum].filter(part => part).join("  ·  ")
            color: Theme.textMuted
        }
    }

    ColumnLayout {
        width: parent.width
        visible: root.player?.lengthSupported ?? false
        spacing: 4

        Box {
            Layout.fillWidth: true
            implicitHeight: 6
            radius: 3
            color: Theme.surfaceHigh

            Box {
                width: parent.width * Math.min(1, (root.player?.position ?? 0) / Math.max(1, root.player?.length ?? 1))
                height: parent.height
                radius: 3
                color: Theme.accent
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                enabled: root.player?.canSeek ?? false
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (root.player)
                        root.player.position = root.player.length * Math.max(0, Math.min(1, (mouse.x - 6) / (width - 12)));
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Txt {
                text: Media.format(root.player?.position ?? 0)
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }

            Item {
                Layout.fillWidth: true
            }

            Txt {
                text: Media.format(root.player?.length ?? 0)
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }
        }
    }

    RowLayout {
        width: parent.width

        IconButton {
            icon: "shuffle"
            visible: root.player?.shuffleSupported ?? false
            highlighted: root.player?.shuffle ?? false
            onClicked: root.player.shuffle = !root.player.shuffle
        }

        Item {
            Layout.fillWidth: true
        }

        IconButton {
            icon: "skip_previous"
            iconSize: 26
            filled: true
            enabled: root.player?.canGoPrevious ?? false
            onClicked: root.player?.previous()
        }

        IconButton {
            implicitWidth: 54
            implicitHeight: 54
            icon: root.player?.isPlaying ? "pause" : "play_arrow"
            iconSize: 30
            filled: true
            highlighted: true
            onClicked: root.player?.togglePlaying()
        }

        IconButton {
            icon: "skip_next"
            iconSize: 26
            filled: true
            enabled: root.player?.canGoNext ?? false
            onClicked: root.player?.next()
        }

        Item {
            Layout.fillWidth: true
        }

        IconButton {
            icon: "swap_horiz"
            visible: Media.players.length > 1
            onClicked: Media.cycle()
        }
    }

    Txt {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.player?.identity ?? ""
        color: Theme.textFaint
        font.pixelSize: Theme.fontSmall
    }
}
