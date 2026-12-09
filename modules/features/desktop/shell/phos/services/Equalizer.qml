pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "EqualizerMath.js" as EqualizerMath

Singleton {
    id: root

    property var draft: null
    property bool bypassed: false

    readonly property string nodeName: "phos_equalizer"
    readonly property PwNode output: Pipewire.defaultAudioSink
    readonly property string outputKey: output?.name ?? ""
    readonly property string outputLabel: Audio.deviceName(output)
    readonly property var remembered: store.outputs[outputKey] ?? ({})
    readonly property bool enabled: remembered.enabled === true
    readonly property var gains: draft ?? readGains(remembered.gains) ?? EqualizerMath.flat
    readonly property var presets: EqualizerMath.presets.concat(Array.from(store.presets)
        .map(preset => ({ name: preset.name, gains: readGains(preset.gains) }))
        .filter(preset => preset.gains !== null))
    readonly property int presetIndex: presets.findIndex(preset => EqualizerMath.same(preset.gains, gains))
    readonly property bool presetIsOwn: presetIndex >= EqualizerMath.presets.length
    readonly property string presetName: presetIndex >= 0 ? presets[presetIndex].name : "Custom"
    readonly property string summary: outputKey === "" ? "No output" : !enabled ? "Off" : bypassed ? "Bypassed" : presetName

    readonly property PwNode node: Pipewire.nodes.values.find(candidate => candidate.name === nodeName) ?? null
    readonly property bool engaged: enabled && node !== null
    readonly property var live: bypassed ? EqualizerMath.flat : gains
    readonly property real headroom: EqualizerMath.headroom(live)
    readonly property string params: engaged ? EqualizerMath.params(live) : ""

    function readGains(stored: var): var {
        const candidate = Array.from(stored ?? [], Number);
        return EqualizerMath.valid(candidate) ? candidate : null;
    }

    function remember(patch: var): void {
        if (outputKey !== "")
            store.outputs = Object.assign({}, store.outputs, { [outputKey]: Object.assign({}, remembered, patch) });
    }

    function setEnabled(wanted: bool): void {
        bypassed = false;
        remember({ enabled: wanted });
    }

    function preview(index: int, gain: real): void {
        draft = gains.map((current, band) => band === index ? EqualizerMath.snapped(gain) : current);
    }

    function commit(): void {
        if (draft === null)
            return;
        remember({ gains: draft });
        draft = null;
    }

    function apply(given: var): void {
        draft = null;
        remember({ gains: readGains(given) ?? EqualizerMath.flat });
    }

    function save(name: string): void {
        const cleaned = name.trim();
        if (cleaned === "" || EqualizerMath.presets.some(preset => preset.name === cleaned))
            return;
        store.presets = store.presets.filter(preset => preset.name !== cleaned).concat([{ name: cleaned, gains: gains }]);
    }

    function forget(name: string): void {
        store.presets = store.presets.filter(preset => preset.name !== name);
    }

    IpcHandler {
        target: "equalizer"

        function toggle(): void {
            root.setEnabled(!root.enabled);
        }

        function bypass(): void {
            root.bypassed = !root.bypassed;
        }

        function preset(name: string): string {
            const chosen = root.presets.find(candidate => candidate.name.toLowerCase() === name.toLowerCase());
            if (!chosen)
                return `unknown preset, the equalizer has: ${root.presets.map(candidate => candidate.name).join(", ")}`;
            root.apply(chosen.gains);
            return "";
        }
    }

    StateFile {
        name: "equalizer"

        JsonAdapter {
            id: store
            property var outputs: ({})
            property var presets: []
        }
    }
}
