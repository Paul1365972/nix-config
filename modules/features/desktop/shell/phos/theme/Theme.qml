pragma Singleton

import QtQuick
import Quickshell
import qs.services
import "Rices.js" as Rices
import "SekaiGroups.js" as SekaiGroups

Singleton {
    id: root

    readonly property var rices: Rices.list
    readonly property var sekaiGroups: SekaiGroups.groups
    readonly property var sekaiGroup: SekaiGroups.find(Settings.sekaiGroup)

    property bool switching: false
    property string pendingRice: ""

    signal commitRequested(string key)

    function resolveRice(key: string): var {
        const base = rices.find(candidate => candidate.key === key) ?? rices[0];
        if (base.key === "tsuki" && Settings.tsukiParchment)
            return Object.assign({}, base, Rices.tsukiParchment);
        if (base.key === "sekaipop") {
            const g = sekaiGroup;
            const dark = Settings.sekaiDark;
            return Object.assign({}, base, {
                light: !dark,
                background: dark ? g.darkSurface : "#ffffff",
                surface: dark ? g.darkSurface : "#ffffff",
                surfaceHigh: dark ? g.darkHigh : g.surfaceHigh,
                outline: dark ? g.darkBorder : g.border,
                frame: dark ? g.darkBorder : g.border,
                barSurface: g.deep,
                barText: "#ffffff",
                barMuted: g.bannerAlt,
                barFrame: dark ? g.darkBorder : g.border,
                bannerTint: g.banner,
                bannerSecondary: g.bannerAlt,
                powerTint: g.a,
                text: dark ? "#f8f4ff" : g.deep,
                textMuted: dark ? g.bannerAlt : g.border,
                textFaint: dark ? Qt.alpha(g.bannerAlt, 0.72) : Qt.alpha(g.border, 0.65),
                accent: g.a,
                accentText: g.deep,
                accentInk: dark ? g.a : g.ink,
                secondary: g.b,
                shadowColor: dark ? "#07040d" : g.shadow,
                backdropColors: g.backdrop
            });
        }
        return base;
    }

    readonly property var rice: resolveRice(Settings.rice)
    readonly property bool light: rice.light
    readonly property bool barBottom: Settings.barEdge === "bottom" ? true : Settings.barEdge === "top" ? false : rice.barBottom
    readonly property bool barFloating: rice.barFloating
    readonly property int edgeGap: rice.edgeGap
    readonly property int barGap: rice.barGap
    readonly property int barHeight: rice.barHeight
    readonly property int barInset: barFloating ? edgeGap : 0
    readonly property int barExclusiveZone: Math.max(0, edgeGap + barHeight + (barFloating ? hardShadow : 0) + barGap - rice.gapsOut)

    readonly property color background: rice.background
    readonly property color surface: rice.surface
    readonly property color surfaceHigh: rice.surfaceHigh
    readonly property color outline: rice.outline
    readonly property color frame: rice.frame
    readonly property color barSurface: rice.barSurface !== "" ? rice.barSurface : panel
    readonly property color barText: rice.barText !== "" ? rice.barText : text
    readonly property color barMuted: rice.barMuted !== "" ? rice.barMuted : textMuted
    readonly property color barFrame: rice.barFrame !== "" ? rice.barFrame : frame
    readonly property color bannerTint: rice.bannerTint
    readonly property color bannerSecondary: rice.bannerSecondary
    readonly property color powerTint: rice.powerTint !== "" ? rice.powerTint : accent
    readonly property color text: rice.text
    readonly property color textMuted: rice.textMuted
    readonly property color textFaint: rice.textFaint
    readonly property bool accentFromWallpaper: Settings.accentFromWallpaper && Wallpapers.hasAccent
    readonly property color accent: accentFromWallpaper
        ? Qt.hsla(Wallpapers.accent.hslHue, Math.max(Wallpapers.accent.hslSaturation, 0.55), light ? 0.72 : 0.68, 1)
        : rice.accent
    readonly property color accentText: accentFromWallpaper ? "#161616" : rice.accentText
    readonly property color accentInk: accentFromWallpaper
        ? Qt.hsla(Wallpapers.accent.hslHue, Math.max(Wallpapers.accent.hslSaturation, 0.55), light ? 0.36 : 0.72, 1)
        : rice.accentInk
    readonly property color secondary: rice.secondary
    readonly property color warning: rice.warning
    readonly property color error: rice.error

    readonly property color panel: Qt.alpha(background, rice.panelOpacity)
    readonly property color hover: Qt.alpha(text, light ? 0.07 : 0.09)
    readonly property color pressed: Qt.alpha(text, light ? 0.13 : 0.16)
    readonly property color scrim: Qt.alpha("#000000", light ? 0.24 : 0.45)

    readonly property int borderWidth: rice.borderWidth
    readonly property int hardShadow: rice.hardShadow
    readonly property color shadowColor: rice.shadowColor
    readonly property bool surfaceGlow: rice.surfaceGlow
    readonly property bool morphPill: rice.morphPill

    readonly property string fontFamily: rice.font
    readonly property string displayFamily: rice.displayFont
    readonly property string iconFamily: "Material Symbols Rounded"

    readonly property int fontSmall: 12
    readonly property int fontBody: 14
    readonly property int fontTitle: 17
    readonly property int fontHeadline: 26
    readonly property int fontDisplay: rice.displaySize

    readonly property int spacing: 8
    readonly property int padding: 14
    readonly property int radius: rice.radius
    readonly property int radiusSmall: Math.round(radius * 0.6)
    readonly property int radiusLarge: Math.round(radius * 1.4)
    readonly property int radiusFull: rice.pills ? 999 : radiusSmall

    readonly property int durationFast: switching ? 0 : (rice.motion === "snap" ? 110 : 140)
    readonly property int duration: switching ? 0 : (rice.motion === "snap" ? 140 : 220)
    readonly property int durationSlow: switching ? 0 : (rice.motion === "snap" ? 200 : 360)
    readonly property int durationColor: switching ? 0 : 280

    function switchTo(key: string): void {
        if (!rices.some(candidate => candidate.key === key))
            return;
        if (key === Settings.rice && !switching)
            return;
        pendingRice = key;
        if (Shell.active !== "" && Shell.active !== "style" && Shell.active !== "edit")
            Shell.active = "";
        Shell.closeMenu();
        if (!switching) {
            switching = true;
            commitTimer.restart();
        }
    }

    function cycle(delta: int): void {
        const index = rices.findIndex(candidate => candidate.key === Settings.rice);
        const current = index >= 0 ? index : 0;
        switchTo(rices[(current + delta + rices.length) % rices.length].key);
    }

    Timer {
        id: commitTimer
        interval: 90
        onTriggered: {
            if (root.pendingRice !== "") {
                root.commitRequested(root.pendingRice);
                Settings.rice = root.pendingRice;
                root.pendingRice = "";
            }
            revealTimer.restart();
        }
    }

    Timer {
        id: revealTimer
        interval: 60
        onTriggered: root.switching = false
    }
}
