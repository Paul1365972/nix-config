pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real microphoneVolume: source?.audio?.volume ?? 0
    readonly property bool microphoneMuted: source?.audio?.muted ?? false

    readonly property list<PwNode> sinks: Pipewire.nodes.values.filter(node => node.isSink && !node.isStream && node.audio)
    readonly property list<PwNode> streams: Pipewire.nodes.values.filter(node => node.isSink && node.isStream && node.audio)

    readonly property string icon: muted ? "volume_off" : volume < 0.01 ? "volume_mute" : volume < 0.5 ? "volume_down" : "volume_up"

    signal changedByUser

    function setVolume(value: real): void {
        if (!sink?.audio)
            return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1.5, value));
        changedByUser();
    }

    function step(delta: real): void {
        setVolume(volume + delta);
    }

    function toggleMute(): void {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
        changedByUser();
    }

    function setMicrophoneVolume(value: real): void {
        if (!source?.audio)
            return;
        source.audio.muted = false;
        source.audio.volume = Math.max(0, Math.min(1, value));
    }

    function toggleMicrophone(): void {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
        changedByUser();
    }

    PwObjectTracker {
        objects: [root.sink, root.source, ...root.sinks, ...root.streams]
    }
}
