pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.services

Singleton {
    id: root

    readonly property list<Scheme> schemes: [
        Midnight {},
        Sakura {},
        Phos {},
        Redstone {},
        Aurora {},
        Paper {}
    ]
    readonly property Scheme scheme: Array.from(schemes).find(candidate => candidate.key === Settings.theme) ?? schemes[0]

    readonly property bool dark: scheme.dark
    readonly property color background: scheme.background
    readonly property color surface: scheme.surface
    readonly property color surfaceHigh: scheme.surfaceHigh
    readonly property color outline: scheme.outline
    readonly property color text: scheme.text
    readonly property color textMuted: scheme.textMuted
    readonly property color textFaint: scheme.textFaint
    readonly property bool accentFromWallpaper: Settings.accentFromWallpaper && Wallpapers.hasAccent
    readonly property color accent: accentFromWallpaper ? Wallpapers.accent : scheme.accent
    readonly property color onAccent: accentFromWallpaper ? (accent.hslLightness > 0.55 ? "#161616" : "#ffffff") : scheme.onAccent
    readonly property color secondary: scheme.secondary
    readonly property color success: scheme.success
    readonly property color warning: scheme.warning
    readonly property color error: scheme.error

    readonly property color panel: Qt.alpha(background, dark ? 0.88 : 0.92)
    readonly property color hover: Qt.alpha(text, 0.08)
    readonly property color pressed: Qt.alpha(text, 0.14)
    readonly property color scrim: Qt.alpha("#000000", dark ? 0.45 : 0.25)

    readonly property string fontFamily: "Rubik"
    readonly property string iconFamily: "Material Symbols Rounded"
    readonly property string monoFamily: "JetBrainsMono Nerd Font"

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

    readonly property bool reducedMotion: UPower.onBattery && (UPower.displayDevice?.percentage ?? 1) < 0.2
    readonly property int durationFast: reducedMotion ? 0 : 140
    readonly property int duration: reducedMotion ? 0 : 240
    readonly property int durationSlow: reducedMotion ? 0 : 420
    readonly property int durationColor: reducedMotion ? 0 : 520

    function cycle(delta: int): void {
        const list = Array.from(schemes);
        Settings.theme = list[(list.indexOf(scheme) + delta + list.length) % list.length].key;
    }

    IpcHandler {
        target: "theme"

        function set(key: string): void {
            Settings.theme = key;
        }

        function next(): void {
            root.cycle(1);
        }
    }
}
