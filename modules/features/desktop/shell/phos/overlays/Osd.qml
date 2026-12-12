import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    property string icon
    property string glyph
    property string note
    property real level: 0
    property bool muted: false
    property real reveal: hideTimer.running ? 1 : 0

    function show(icon: string, level: real, muted: bool, note = "", glyph = ""): void {
        root.icon = icon;
        root.level = level;
        root.muted = muted;
        root.note = note;
        root.glyph = glyph;
        hideTimer.restart();
    }

    Behavior on reveal {
        NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic }
    }

    screen: Shell.focusedScreen
    visible: (hideTimer.running || reveal > 0) && Shell.focusedScreen !== null
    anchors.bottom: true
    margins.bottom: Theme.barBottom ? Theme.barReach + 22 : 42
    implicitWidth: Math.min(card.implicitWidth, (screen?.width ?? 400) - 24)
    implicitHeight: card.implicitHeight + 8 + Theme.hardShadow
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-osd"
    mask: Region {}

    Timer { id: hideTimer; interval: 1400 }

    Connections {
        target: Audio.sink?.ready ? Audio.sink.audio : null
        function onVolumeChanged(): void { root.show(Audio.icon, Audio.volume, Audio.muted); }
        function onMutedChanged(): void { root.show(Audio.icon, Audio.volume, Audio.muted); }
    }

    Connections {
        target: Audio.source?.ready ? Audio.source.audio : null
        function onMutedChanged(): void {
            root.show(Audio.microphoneMuted ? "mic_off" : "mic", Audio.microphoneVolume, Audio.microphoneMuted);
        }
    }

    Connections {
        target: Brightness
        function onChangedByUser(level: real): void { root.show("brightness_6", level, false); }
    }

    Connections {
        target: InputMode
        function onSwitched(): void { root.show("", 0, false, InputMode.label, InputMode.glyph); }
    }

    Connections {
        target: Voice
        function onMuteSwitched(): void {
            if (Voice.deafened)
                root.show("headset_off", 0, true, "Deafened on Discord");
            else if (Voice.muted)
                root.show("mic_off", 0, true, "Muted on Discord");
            else
                root.show("mic", 0, false, "Unmuted on Discord");
        }
        function onUnreachable(): void { root.show("link_off", 0, true, "Discord is not running"); }
    }

    OsdCard {
        id: card

        y: (1 - root.reveal) * 8
        width: parent.width
        opacity: root.reveal
        scale: Theme.spring ? 0.9 + root.reveal * 0.1 : 1
        icon: root.icon
        level: root.level
        muted: root.muted
        note: root.note
        glyph: root.glyph
    }
}
