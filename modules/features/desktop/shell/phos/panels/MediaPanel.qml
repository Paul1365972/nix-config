pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.theme
import qs.services
import qs.components
import "../services/Duration.js" as Duration

Popout {
    id: root

    readonly property MprisPlayer player: Media.player
    readonly property bool timed: (player?.lengthSupported ?? false) && player.length > 0
    property string page: ""
    property int travel: 1
    readonly property var tabs: [
        { key: "lyrics", label: "Lyrics", icon: "lyrics", body: lyricsPage },
        { key: "sound", label: "Sound", icon: "speaker", body: soundPage },
        { key: "eq", label: "EQ", icon: "equalizer", body: equalizerPage }
    ]
    readonly property int index: tabs.findIndex(tab => tab.key === page)

    name: "media"
    cardWidth: 414
    nested: page !== ""
    onBackRequested: page = ""

    Timer {
        interval: 1000
        repeat: true
        running: root.timed && root.player.isPlaying
        onTriggered: root.player?.positionChanged()
    }

    Column {
        id: playback
        width: parent.width
        spacing: 6
        visible: root.player !== null

        NowPlaying { id: hero; width: parent.width }

        RowLayout {
            visible: root.timed
            width: parent.width
            spacing: 10

            Txt {
                text: Duration.clock(seek.fraction * (root.player?.length ?? 0))
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                font.family: Theme.monoFamily
            }

            TrackSlider {
                id: seek
                Layout.fillWidth: true
                enabled: root.player?.canSeek ?? false
                label: "Track position"
                description: Duration.clock(fraction * (root.player?.length ?? 0))
                value: root.timed ? root.player.position / root.player.length : 0
                increment: root.timed ? 5 / root.player.length : 0
                deferred: true
                tint: hero.ink
                onMoved: value => { if (root.timed) root.player.position = root.player.length * value; }
            }

            Txt {
                text: Duration.clock(root.player?.length ?? 0)
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                font.family: Theme.monoFamily
            }
        }

        RowLayout {
            width: parent.width
            spacing: 14

            IconButton {
                icon: "shuffle"
                keyboard: true
                Accessible.name: "Shuffle"
                enabled: root.player?.shuffleSupported ?? false
                opacity: enabled ? 1 : 0
                highlighted: root.player?.shuffle ?? false
                onClicked: root.player.shuffle = !root.player.shuffle
            }
            Item { Layout.fillWidth: true }
            Transport {
                icon: "skip_previous"
                Accessible.name: "Previous"
                enabled: root.player?.canGoPrevious ?? false
                onClicked: root.player?.previous()
            }
            Transport {
                implicitWidth: 50
                implicitHeight: 50
                icon: root.player?.isPlaying ? "pause" : "play_arrow"
                iconSize: 28
                highlighted: true
                tactileShadow: true
                Accessible.name: root.player?.isPlaying ? "Pause" : "Play"
                enabled: root.player?.canTogglePlaying ?? false
                onClicked: root.player?.togglePlaying()
            }
            Transport {
                icon: "skip_next"
                Accessible.name: "Next"
                enabled: root.player?.canGoNext ?? false
                onClicked: root.player?.next()
            }
            Item { Layout.fillWidth: true }
            IconButton {
                keyboard: true
                Accessible.name: "Repeat"
                icon: root.player?.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
                enabled: root.player?.loopSupported ?? false
                opacity: enabled ? 1 : 0
                highlighted: enabled && root.player.loopState !== MprisLoopState.None
                onClicked: {
                    const state = root.player.loopState;
                    root.player.loopState = state === MprisLoopState.None ? MprisLoopState.Playlist
                        : state === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None;
                }
            }
        }
    }

    component Transport: IconButton {
        iconSize: 25
        keyboard: true
        filled: true
        opacity: enabled ? 1 : 0.4
    }

    Segmented {
        id: selector
        visible: playback.visible
        width: parent.width
        options: root.tabs
        currentKey: root.page
        onSelected: key => {
            root.travel = options.findIndex(tab => tab.key === key) < root.index ? -1 : 1;
            root.page = key === root.page ? "" : key;
        }
    }

    PageViewport {
        visible: playback.visible && root.index >= 0
        width: parent.width
        page: visible ? root.tabs[root.index]?.body ?? null : null
        direction: root.travel
        limit: Math.max(130, root.contentLimit - playback.height - selector.height - 2 * root.contentSpacing)
    }

    Component {
        id: lyricsPage

        LyricsView {
            implicitHeight: 180
            reading: visible
            lookup: false
            consentLabel: "Allow while open"
            onConsent: lookup = true
        }
    }

    Component { id: soundPage; AudioMixer { includeEqualizer: false } }
    Component {
        id: equalizerPage
        ColumnLayout {
            RowLayout {
                Layout.fillWidth: true
                Txt { Layout.fillWidth: true; text: Equalizer.outputLabel || "No output" }
                EqualizerSwitch {}
            }
            EqualizerControls { Layout.fillWidth: true }
        }
    }

    EmptyState {
        visible: !playback.visible
        width: parent.width
        icon: "music_off"
        title: "Nothing playing"
    }
}
