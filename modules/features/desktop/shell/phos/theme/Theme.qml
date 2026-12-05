pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property var schemes: [
        {
            key: "midnight", name: "Midnight", dark: true,
            background: "#131210", surface: "#1c1a17", surfaceHigh: "#27231e", outline: "#36312a",
            text: "#f5f1ea", textMuted: "#cdc5b8", textFaint: "#8f877b",
            accent: "#ec6f98", onAccent: "#1f0e15", secondary: "#6398f7", warning: "#e3a33b", error: "#f06068",
            glows: ["#ec6f98", "#e3a33b", "#6398f7"],
            terminal: ["#1c1a17", "#f06068", "#38bd8f", "#e3a33b", "#6398f7", "#ec6f98", "#3bb0ca", "#cdc5b8",
                "#4a443c", "#ff8088", "#5fd4a8", "#f0bd62", "#86b0ff", "#f48fb1", "#67c8dd", "#f5f1ea"]
        },
        {
            key: "sakura", name: "Sakura", dark: true,
            background: "#17121c", surface: "#201927", surfaceHigh: "#2c2335", outline: "#3b3047",
            text: "#f7eff9", textMuted: "#d6c6de", textFaint: "#9b88a7",
            accent: "#ff9ec7", onAccent: "#2c0f20", secondary: "#b4a0ff", warning: "#ffd28a", error: "#ff7a90",
            glows: ["#ff9ec7", "#b4a0ff", "#ffd28a"],
            terminal: ["#201927", "#ff7a90", "#8be0b6", "#ffd28a", "#b4a0ff", "#ff9ec7", "#8fd8f0", "#d6c6de",
                "#4a3d57", "#ff9aab", "#a9f0cd", "#ffe1aa", "#cbbcff", "#ffbcd9", "#b0e8f8", "#f7eff9"]
        },
        {
            key: "phos", name: "Phos", dark: true,
            background: "#0d1316", surface: "#141d21", surfaceHigh: "#1d292e", outline: "#28383e",
            text: "#e8f4f2", textMuted: "#b4cdc9", textFaint: "#74908c",
            accent: "#5de4c7", onAccent: "#03241d", secondary: "#7cc7f5", warning: "#f0c674", error: "#f2738a",
            glows: ["#5de4c7", "#7cc7f5", "#b9f3e4"],
            terminal: ["#141d21", "#f2738a", "#8bd96f", "#f0c674", "#7cc7f5", "#c792ea", "#5de4c7", "#b4cdc9",
                "#33464d", "#ff96a8", "#a9ef8e", "#ffd894", "#9fd9ff", "#dbb2f5", "#8ff2dc", "#e8f4f2"]
        },
        {
            key: "redstone", name: "Redstone", dark: true,
            background: "#141111", surface: "#1d1818", surfaceHigh: "#292222", outline: "#392f2e",
            text: "#f4ede9", textMuted: "#d0c3bd", textFaint: "#92857f",
            accent: "#ff5a4f", onAccent: "#2b0705", secondary: "#ffb347", warning: "#ffd166", error: "#ff6b6b",
            glows: ["#ff5a4f", "#ffb347", "#a8322b"],
            terminal: ["#1d1818", "#ff5a4f", "#7fd48a", "#ffd166", "#6fa8ff", "#e07ad8", "#5fd0d0", "#d0c3bd",
                "#463b3a", "#ff8077", "#a2eaa9", "#ffe08f", "#94c0ff", "#f2a0ec", "#8ae6e6", "#f4ede9"]
        },
        {
            key: "aurora", name: "Aurora", dark: true,
            background: "#0c1020", surface: "#131a2e", surfaceHigh: "#1c2541", outline: "#293353",
            text: "#e9eeff", textMuted: "#bcc6e6", textFaint: "#7a86ad",
            accent: "#8fb0ff", onAccent: "#0a1433", secondary: "#c39bff", warning: "#fcd34d", error: "#fb7185",
            glows: ["#6ee7b7", "#8fb0ff", "#c39bff"],
            terminal: ["#131a2e", "#fb7185", "#6ee7b7", "#fcd34d", "#8fb0ff", "#c39bff", "#67e8f9", "#bcc6e6",
                "#333f66", "#fda4af", "#a7f3d0", "#fde68a", "#b4c9ff", "#dcc2ff", "#a5f3fc", "#e9eeff"]
        },
        {
            key: "paper", name: "Paper", dark: false,
            background: "#f4efe4", surface: "#fbf8f1", surfaceHigh: "#ebe4d6", outline: "#d8cfbd",
            text: "#1d1a16", textMuted: "#4d463c", textFaint: "#857b6c",
            accent: "#d9434f", onAccent: "#fff6f0", secondary: "#2f62c8", warning: "#b86e08", error: "#c62f3a",
            glows: ["#f2bfae", "#c4d5f2", "#f3dfa8"],
            terminal: ["#1d1a16", "#c62f3a", "#23845b", "#9a6a00", "#2f62c8", "#a3367f", "#1b7f8c", "#d8cfbd",
                "#5c5448", "#e0505c", "#2f9e6e", "#b8860b", "#4a7de0", "#c04f9a", "#2a97a6", "#f4efe4"]
        }
    ]
    readonly property var scheme: schemes.find(candidate => candidate.key === Settings.theme) ?? schemes[0]

    readonly property bool dark: scheme.dark
    readonly property color background: scheme.background
    readonly property color surface: scheme.surface
    readonly property color surfaceHigh: scheme.surfaceHigh
    readonly property color outline: scheme.outline
    readonly property color text: scheme.text
    readonly property color textMuted: scheme.textMuted
    readonly property color textFaint: scheme.textFaint
    readonly property bool accentFromWallpaper: Settings.accentFromWallpaper && Wallpapers.hasAccent
    readonly property color accent: accentFromWallpaper
        ? Qt.hsla(Wallpapers.accent.hslHue, Math.max(Wallpapers.accent.hslSaturation, 0.55), dark ? 0.72 : 0.44, 1)
        : scheme.accent
    readonly property color onAccent: accentFromWallpaper
        ? (accent.hslLightness > 0.55 ? "#161616" : "#ffffff")
        : scheme.onAccent
    readonly property color secondary: scheme.secondary
    readonly property color warning: scheme.warning
    readonly property color error: scheme.error

    readonly property color panel: Qt.alpha(background, dark ? 0.88 : 0.92)
    readonly property color hover: Qt.alpha(text, 0.08)
    readonly property color pressed: Qt.alpha(text, 0.14)
    readonly property color scrim: Qt.alpha("#000000", dark ? 0.45 : 0.25)

    readonly property string fontFamily: "Rubik"
    readonly property string iconFamily: "Material Symbols Rounded"

    readonly property int fontSmall: 12
    readonly property int fontBody: 14
    readonly property int fontTitle: 17
    readonly property int fontHeadline: 26
    readonly property int fontDisplay: 72

    readonly property int spacing: 8
    readonly property int padding: 14
    readonly property int radiusSmall: 10
    readonly property int radius: 16
    readonly property int radiusLarge: 24
    readonly property int barHeight: 38

    readonly property int durationFast: 140
    readonly property int duration: 240
    readonly property int durationSlow: 400
    readonly property int durationColor: 350

    function cycle(delta: int): void {
        Settings.theme = schemes[(schemes.indexOf(scheme) + delta + schemes.length) % schemes.length].key;
    }

    function hex(c: color): string {
        return c.toString().slice(1, 7);
    }

    function applyHyprland(): void {
        const lua = `hl.config({ general = { col = { active_border = "rgb(${hex(accent)})", inactive_border = "rgba(${hex(outline)}aa)" } }, misc = { background_color = "rgb(${hex(background)})" } })`;
        Quickshell.execDetached(["hyprctl", "eval", lua]);
    }

    function apply(): void {
        applyHyprland();
        const lines = [
            `foreground ${text}`,
            `background ${background}`,
            `selection_foreground ${onAccent}`,
            `selection_background ${accent}`,
            `cursor ${accent}`,
            `cursor_text_color ${background}`,
            `url_color ${secondary}`,
            `active_border_color ${accent}`,
            `inactive_border_color ${outline}`,
            `active_tab_foreground ${onAccent}`,
            `active_tab_background ${accent}`,
            `inactive_tab_foreground ${textMuted}`,
            `inactive_tab_background ${surface}`,
            `tab_bar_background ${background}`,
            ...scheme.terminal.map((color, index) => `color${index} ${color}`)
        ];
        kitty.setText(lines.join("\n") + "\n");
        Quickshell.execDetached(["dconf", "write", "/org/gnome/desktop/interface/color-scheme", dark ? "'prefer-dark'" : "'prefer-light'"]);
        Quickshell.execDetached(["dconf", "write", "/org/gnome/desktop/interface/gtk-theme", dark ? "'adw-gtk3-dark'" : "'adw-gtk3'"]);
    }

    Component.onCompleted: Qt.callLater(apply)
    onSchemeChanged: Qt.callLater(apply)
    onAccentChanged: Qt.callLater(apply)

    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "configreloaded")
                root.applyHyprland();
        }
    }

    FileView {
        id: kitty
        path: `${Quickshell.env("HOME")}/.config/kitty/phos-theme.conf`
        preload: false
        printErrors: false
        atomicWrites: true
        onSaved: Quickshell.execDetached(["pkill", "-USR1", "-x", "kitty"])
    }

    IpcHandler {
        target: "theme"
        function set(key: string): void { Settings.theme = key; }
        function next(): void { root.cycle(1); }
    }
}
