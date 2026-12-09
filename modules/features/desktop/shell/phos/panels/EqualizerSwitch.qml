import qs.services
import qs.components

Segmented {
    enabled: Equalizer.outputKey !== ""
    opacity: enabled ? 1 : 0.45
    options: [{ key: "off", label: "Off" }, { key: "on", label: "On" }]
    currentKey: Equalizer.enabled ? "on" : "off"
    onSelected: key => Equalizer.setEnabled(key === "on")
}
