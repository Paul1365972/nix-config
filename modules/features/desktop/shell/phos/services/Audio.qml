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

    readonly property string icon: muted ? "volume_off" : volume < 0.01 ? "volume_mute" : volume < 0.5 ? "volume_down" : "volume_up"

    readonly property list<PwNode> endpoints: Pipewire.nodes.values.filter(node => node.audio && !node.isStream)
    readonly property var outputs: devicesOf(true)
    readonly property var inputs: devicesOf(false)

    readonly property var connections: ({
        builtin: { rank: 0, detail: "", outputIcon: "speaker", inputIcon: "mic" },
        display: { rank: 1, detail: "HDMI", outputIcon: "monitor", inputIcon: "mic" },
        usb: { rank: 2, detail: "USB", outputIcon: "headphones", inputIcon: "mic" },
        bluetooth: { rank: 3, detail: "Bluetooth", outputIcon: "headphones", inputIcon: "headset_mic" },
        other: { rank: 4, detail: "", outputIcon: "speaker", inputIcon: "mic" }
    })
    readonly property var formFactorIcons: ({
        headset: { output: "headphones", input: "headset_mic" },
        handsfree: { output: "headphones", input: "headset_mic" },
        headphone: { output: "headphones", input: "mic" },
        speaker: { output: "speaker", input: "mic" },
        hifi: { output: "speaker", input: "mic" },
        portable: { output: "speaker", input: "mic" },
        car: { output: "directions_car", input: "directions_car" },
        tv: { output: "tv", input: "tv" },
        webcam: { output: "videocam", input: "videocam" }
    })

    function setVolume(value: real): void {
        if (!sink?.audio)
            return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1.5, value));
    }

    function setMicrophoneVolume(level: real): void {
        if (source?.audio)
            source.audio.volume = Math.max(0, Math.min(1, level));
    }

    function toggleMicrophone(): void {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
    }

    function step(delta: real): void {
        setVolume(volume + delta);
    }

    function toggleMute(): void {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }

    function devicesOf(playback: bool): var {
        return endpoints
            .filter(node => node.isSink === playback && (node.properties["device.id"] !== undefined || node.properties["device.api"] === "dsp"))
            .sort((left, right) => connections[connectionOf(left)].rank - connections[connectionOf(right)].rank || deviceName(left).localeCompare(deviceName(right)));
    }

    function deviceName(node: PwNode): string {
        return node?.nickname || node?.description || node?.name || "";
    }

    function connectionOf(node: PwNode): string {
        const properties = node?.properties ?? {};
        const bus = properties["device.api"] === "bluez5" ? "bluetooth" : properties["device.bus"] ?? "";
        if (bus === "bluetooth")
            return "bluetooth";
        if (`${node?.name ?? ""} ${properties["device.profile.name"] ?? ""}`.toLowerCase().includes("hdmi"))
            return "display";
        if (bus === "usb")
            return "usb";
        if (bus === "pci" || properties["device.form_factor"] === "internal")
            return "builtin";
        return "other";
    }

    function deviceIcon(node: PwNode): string {
        const connection = connections[connectionOf(node)];
        const byFormFactor = formFactorIcons[node?.properties["device.form_factor"] ?? ""];
        if (node?.isSink)
            return byFormFactor?.output ?? connection.outputIcon;
        return byFormFactor?.input ?? connection.inputIcon;
    }

    function deviceDetail(node: PwNode): string {
        const detail = connections[connectionOf(node)].detail;
        return deviceName(node).toLowerCase().includes(detail.toLowerCase()) ? "" : detail;
    }

    PwObjectTracker {
        objects: [root.sink, root.source, ...root.endpoints]
    }
}
