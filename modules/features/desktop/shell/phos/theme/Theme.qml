pragma Singleton

import QtQuick
import Quickshell
import qs.services
import "Styles.js" as Styles
import "Palettes.js" as Palettes

Singleton {
    id: root

    readonly property var styles: Styles.list
    readonly property var look: resolve(Look.styleKey, Look.paletteKey, Look.bar)

    property bool switching: false

    signal commitRequested

    readonly property bool light: look.light
    readonly property string barShell: look.bar.shell
    readonly property bool barBottom: look.bar.edge === "bottom"
    readonly property bool barFloating: barShell !== "flat"
    readonly property int barGap: look.barGap
    readonly property int barHeight: look.barHeight
    readonly property int barInset: barFloating ? look.edgeGap : 0
    readonly property int barShadow: barFloating ? hardShadow : 0
    readonly property int barReach: barInset + barHeight + barShadow + barGap
    readonly property int barExclusiveZone: Math.max(0, barReach - look.gapsOut)

    readonly property color background: look.background
    readonly property color surface: look.surface
    readonly property color surfaceHigh: look.surfaceHigh
    readonly property color outline: look.outline
    readonly property color frame: look.frame
    readonly property color barSurface: look.barSurface
    readonly property color barText: look.barText
    readonly property color barMuted: look.barMuted
    readonly property color barFrame: look.barFrame
    readonly property color bannerTint: look.bannerTint
    readonly property color bannerSecondary: look.bannerSecondary
    readonly property color bannerInk: look.bannerInk
    readonly property color powerTint: look.powerTint !== "" ? look.powerTint : accent
    readonly property color text: look.text
    readonly property color textMuted: look.textMuted
    readonly property color textFaint: look.textFaint
    readonly property bool accentFromWallpaper: Look.accentFromWallpaper && Wallpapers.hasAccent
    readonly property color accent: accentFromWallpaper
        ? Qt.hsla(Wallpapers.accent.hslHue, Math.max(Wallpapers.accent.hslSaturation, 0.55), light ? 0.72 : 0.68, 1)
        : look.accent
    readonly property color accentText: accentFromWallpaper ? "#161616" : look.accentText
    readonly property color accentInk: accentFromWallpaper
        ? Qt.hsla(Wallpapers.accent.hslHue, Math.max(Wallpapers.accent.hslSaturation, 0.55), light ? 0.36 : 0.72, 1)
        : look.accentInk
    readonly property color secondary: look.secondary
    readonly property color warning: look.warning
    readonly property color error: look.error

    readonly property color panel: Qt.alpha(background, look.panelOpacity)
    readonly property color hover: Qt.alpha(text, light ? 0.07 : 0.09)
    readonly property color pressed: Qt.alpha(text, light ? 0.13 : 0.16)
    readonly property color scrim: Qt.alpha("#000000", light ? 0.24 : 0.45)

    readonly property int borderWidth: look.borderWidth
    readonly property int hardShadow: look.hardShadow
    readonly property int shadowDx: look.shadowDx
    readonly property int shadowDy: look.shadowDy
    readonly property color shadowColor: look.shadowColor
    readonly property bool surfaceGlow: look.surfaceGlow
    readonly property bool morphPill: look.morphPill

    readonly property string fontFamily: look.font
    readonly property string displayFamily: look.displayFont
    readonly property string iconFamily: "Material Symbols Rounded"
    readonly property string monoFamily: "JetBrainsMono Nerd Font"

    readonly property int fontSmall: 12
    readonly property int fontBody: 14
    readonly property int fontTitle: 17
    readonly property int fontHeadline: 26
    readonly property int fontDisplay: look.displaySize

    readonly property int spacing: 8
    readonly property int padding: 14
    readonly property int radius: look.radius
    readonly property int radiusSmall: Math.round(radius * 0.6)
    readonly property int radiusLarge: Math.round(radius * 1.4)
    readonly property int radiusFull: look.pills ? 999 : radiusSmall

    readonly property int durationFast: switching ? 0 : (look.motion === "snap" ? 110 : 140)
    readonly property int duration: switching ? 0 : (look.motion === "snap" ? 140 : 220)
    readonly property int durationSlow: switching ? 0 : (look.motion === "snap" ? 200 : 360)
    readonly property int durationColor: switching ? 0 : 280

    function resolve(styleKey: string, paletteKey: string, bar: var): var {
        const colors = Palettes.find(paletteKey);
        const shape = Styles.find(styleKey);
        return Object.assign({}, colors, shape, {
            paletteTitle: colors.title ?? colors.name,
            hardShadow: Math.max(Math.abs(shape.shadowDx), Math.abs(shape.shadowDy)),
            barSurface: colors.barSurface || Qt.alpha(colors.background, shape.panelOpacity),
            barText: colors.barText || colors.text,
            barMuted: colors.barMuted || colors.textMuted,
            barFrame: colors.barFrame || colors.frame,
            bannerInk: colors.bannerInk || colors.text,
            bar: bar
        });
    }

    function resolved(parts: var): var {
        return resolve(parts.style, parts.palette, parts.bar);
    }

    function palettesOf(styleKey: string): var {
        return Styles.find(styleKey).palettes.map(key => Palettes.find(key));
    }

    Connections {
        target: Look

        function onStagedChanged(): void {
            if (Look.staged === null)
                return;
            if (Shell.active !== "edit")
                Shell.active = "";
            Shell.closeMenu();
            root.switching = true;
            if (!commitTimer.running) {
                revealTimer.stop();
                commitTimer.restart();
            }
        }
    }

    Timer {
        id: commitTimer
        interval: 90
        onTriggered: {
            root.commitRequested();
            Look.commit();
            revealTimer.restart();
        }
    }

    Timer {
        id: revealTimer
        interval: 60
        onTriggered: root.switching = false
    }
}
