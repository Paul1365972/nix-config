pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray

Singleton {
    id: root

    property string method: ""

    readonly property var glyphs: ({ mozc: "あ", anthy: "あ", kkc: "あ", skk: "あ", hangul: "한", pinyin: "拼", rime: "中" })
    readonly property SystemTrayItem indicator: SystemTray.items.values.find(item => item.id === "Fcitx") ?? null
    readonly property string announcement: indicator ? `${indicator.icon} ${indicator.tooltipTitle}` : ""
    readonly property bool available: indicator !== null
    readonly property bool composing: method !== "" && !method.startsWith("keyboard-")
    readonly property string glyph: composing ? (glyphs[method] ?? "文") : "A"
    readonly property string label: indicator?.tooltipTitle || method

    signal switched

    onAnnouncementChanged: {
        if (reader.running)
            reader.outdated = true;
        else
            reader.running = true;
    }

    function receive(name: string): void {
        const changed = method !== "" && name !== "" && method !== name;
        method = available ? name : "";
        if (changed)
            switched();
    }

    function toggle(): void {
        Quickshell.execDetached(["fcitx5-remote", "-t"]);
    }

    Process {
        id: reader

        property bool outdated: false

        command: ["fcitx5-remote", "-n"]
        stdout: StdioCollector {
            onStreamFinished: root.receive(text.trim())
        }
        onExited: {
            if (!outdated)
                return;
            outdated = false;
            running = true;
        }
    }
}
