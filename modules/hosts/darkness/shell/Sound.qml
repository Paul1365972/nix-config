pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNodeAudio audio: sink?.ready ? sink.audio : null
    readonly property real volume: audio?.volume ?? 0
    readonly property bool muted: audio?.muted ?? false
    readonly property string icon: muted ? "volume_off" : "volume_up"
    readonly property string percent: `${Math.round(volume * 100)} %`

    function setVolume(volume: real): void {
        audio.muted = false;
        audio.volume = Math.max(0, Math.min(1, volume));
    }

    function toggleMuted(): void {
        audio.muted = !audio.muted;
    }

    PwObjectTracker {
        objects: [root.sink]
    }
}
