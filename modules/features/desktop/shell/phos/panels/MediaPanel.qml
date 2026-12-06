pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    readonly property MprisPlayer player: Media.player
    readonly property bool isVinyl: Theme.rice.key === "studio"
    readonly property bool isPastelSpectrum: Theme.rice.key === "bruteon" || Theme.rice.key === "sekaipop"
    readonly property var pastelBands: [Theme.accent, Theme.secondary, Theme.bannerTint, Theme.bannerSecondary]
    readonly property bool playing: player?.isPlaying ?? false
    property bool spectrumHeld: false

    name: "media"
    cardWidth: 400

    function holdSpectrum(wanted: bool): void {
        if (wanted === spectrumHeld)
            return;
        spectrumHeld = wanted;
        if (wanted)
            Cava.acquire();
        else
            Cava.release();
    }

    onPlayingChanged: holdSpectrum(playing)
    Component.onCompleted: holdSpectrum(playing)
    Component.onDestruction: holdSpectrum(false)

    Timer {
        interval: 1000
        repeat: true
        running: root.playing
        onTriggered: root.player?.positionChanged()
    }

    ClippingRectangle {
        width: parent.width
        height: 204
        radius: Theme.radius
        color: Theme.surfaceHigh
        border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
        border.color: Theme.frame

        Row {
            id: spectrum
            width: parent.width - 16
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 6 }
            height: parent.height * 0.52
            spacing: 4
            opacity: root.isPastelSpectrum ? 0.85 : 0.55

            Repeater {
                model: 32

                Rectangle {
                    required property int index
                    anchors.bottom: parent.bottom
                    width: (spectrum.width - 31 * spectrum.spacing) / 32
                    height: Math.max(3, parent.height * (Cava.bars[index] ?? 0) / 100)
                    radius: Theme.radiusFull
                    color: root.isPastelSpectrum ? root.pastelBands[index % root.pastelBands.length] : Theme.accent
                    border.width: root.isPastelSpectrum ? 1 : 0
                    border.color: Theme.frame
                }
            }
        }

        ClippingRectangle {
            id: disc
            anchors.centerIn: parent
            width: 148
            height: 148
            radius: root.isVinyl ? 74 : Theme.radius
            color: Theme.surface
            border.width: root.isVinyl ? 3 : Theme.borderWidth
            border.color: root.isVinyl ? Qt.alpha(Theme.accent, 0.7) : Theme.frame

            RotationAnimator {
                target: disc
                from: 0
                to: 360
                duration: 14000
                loops: Animation.Infinite
                running: root.isVinyl && root.playing && !Shell.powerSaving
            }

            Image {
                id: art
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Icon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                name: "music_note"
                size: 54
                color: Theme.textFaint
            }

            Rectangle {
                visible: root.isVinyl
                anchors.centerIn: parent
                width: 28
                height: 28
                radius: 14
                color: Theme.background
                border.width: 4
                border.color: Theme.accent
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
            text: [root.player?.trackArtist, root.player?.trackAlbum].filter(Boolean).join("  ·  ")
            color: Theme.textMuted
        }
    }

    ColumnLayout {
        width: parent.width
        visible: root.player?.lengthSupported ?? false
        spacing: 4

        Box {
            Layout.fillWidth: true
            implicitHeight: 7
            radius: Theme.radiusFull
            color: Theme.surfaceHigh
            border.width: Theme.borderWidth > 1 ? 1.5 : 0
            border.color: Theme.frame

            Box {
                width: parent.width * Math.min(1, (root.player?.position ?? 0) / Math.max(1, root.player?.length ?? 1))
                height: parent.height
                radius: Theme.radiusFull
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
            Txt { text: Media.format(root.player?.position ?? 0); color: Theme.textFaint; font.pixelSize: Theme.fontSmall }
            Item { Layout.fillWidth: true }
            Txt { text: Media.format(root.player?.length ?? 0); color: Theme.textFaint; font.pixelSize: Theme.fontSmall }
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

        Item { Layout.fillWidth: true }

        IconButton {
            icon: "skip_previous"
            iconSize: 26
            filled: true
            tactileShadow: Theme.hardShadow > 0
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
            tactileShadow: Theme.hardShadow > 0
            onClicked: root.player?.togglePlaying()
        }

        IconButton {
            icon: "skip_next"
            iconSize: 26
            filled: true
            tactileShadow: Theme.hardShadow > 0
            enabled: root.player?.canGoNext ?? false
            onClicked: root.player?.next()
        }

        Item { Layout.fillWidth: true }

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
