pragma Singleton

import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root

    readonly property var tsukiPalette: Settings.tsukiParchment ? {
        light: true,
        background: "#d5cfb8", surface: "#e4dec8", surfaceHigh: "#ccc5ab", outline: "#6e6858", frame: "#2c2922",
        text: "#2c2922", textMuted: "#544f42", textFaint: "#787262",
        accent: "#2c2922", accentText: "#e4dec8", secondary: "#6e6858", warning: "#a66c1a", error: "#a83228",
        backdropColors: ["#d5cfb8", "#2c2922", "#6e6858"],
        terminal: ["#e4dec8", "#a83228", "#4d6b3c", "#9a6b1f", "#3d5a80", "#7c4a6b", "#3a6b6b", "#544f42",
            "#a8a18c", "#c44536", "#60854b", "#b88228", "#4f72a0", "#995c85", "#4c8787", "#2c2922"]
    } : {
        light: false,
        background: "#09090b", surface: "#111216", surfaceHigh: "#1c1e24", outline: "#3a3e48", frame: "#f0f0f0",
        text: "#f4f4f4", textMuted: "#bdbdbd", textFaint: "#7a7a7a",
        accent: "#f4f4f4", accentText: "#09090b", secondary: "#9ca3af", warning: "#e8d27a", error: "#ff5c5c",
        backdropColors: ["#09090b", "#f4f4f4", "#7a7a7a"],
        terminal: ["#111216", "#ff5c5c", "#b5d6a7", "#e8d27a", "#9db8d9", "#cfa8d6", "#a3d4d0", "#bdbdbd",
            "#4d4d4d", "#ff8a8a", "#cfe8c4", "#f3e3a3", "#bdd2ec", "#e3c6e8", "#c2e6e3", "#f4f4f4"]
    }

    readonly property var rices: [
        {
            key: "studio", name: "Studio", mood: "Smoked glass and vinyl, for work",
            light: false,
            background: "#131210", surface: "#1c1a17", surfaceHigh: "#27231e", outline: "#3a352f", frame: "#3a352f",
            barSurface: "", barText: "", barMuted: "", barFrame: "",
            bannerTint: "#27231e", bannerSecondary: "#1c1a17",
            text: "#f5f1ea", textMuted: "#cdc5b8", textFaint: "#8f877b",
            accent: "#ec6f98", accentText: "#1f0e15", accentInk: "#ec6f98", secondary: "#6398f7", warning: "#e3a33b", error: "#f06068",
            terminal: ["#1c1a17", "#f06068", "#38bd8f", "#e3a33b", "#6398f7", "#ec6f98", "#3bb0ca", "#cdc5b8",
                "#4a443c", "#ff8088", "#5fd4a8", "#f0bd62", "#86b0ff", "#f48fb1", "#67c8dd", "#f5f1ea"],
            font: "Inter", displayFont: "Inter", displayWeight: Font.Light, displaySize: 96,
            radius: 12, pills: true, panelOpacity: 0.82, borderWidth: 1, surfaceGlow: true,
            hardShadow: 0, shadowColor: "#000000", pressDepth: 0, morphPill: false,
            barBottom: false, barFloating: true, barHeight: 36, barLayout: "capsule", numberedWorkspaces: false,
            backdrop: "glow", backdropColors: ["#ec6f98", "#e3a33b", "#6398f7"],
            desktopClock: false, clockStyle: "plain", transitionDefault: "contagion", ribbonSkew: -14,
            gapsIn: 4, gapsOut: 8, rounding: 12, borderSize: 1, blur: true, shadow: true, motion: "smooth"
        },
        {
            key: "bruteon", name: "Bruteon", mood: "Warm cream cards, crisp ink",
            light: true,
            background: "#f6f0e8", surface: "#fffaf3", surfaceHigh: "#ece2d5", outline: "#191919", frame: "#191919",
            barSurface: "#f6f0e8", barText: "#191919", barMuted: "#4a433d", barFrame: "#191919",
            bannerTint: "#f9b58a", bannerSecondary: "#d9c5f7",
            text: "#191919", textMuted: "#4a433d", textFaint: "#786e65",
            accent: "#bce39e", accentText: "#191919", accentInk: "#36692b", secondary: "#f9b58a", warning: "#f5c26b", error: "#e05252",
            terminal: ["#fffaf3", "#c94242", "#47823a", "#a87018", "#3b6ea5", "#7a4ca0", "#2f7d7a", "#4a433d",
                "#8a8076", "#e05a5a", "#5ca34c", "#c98924", "#5089c6", "#9562bd", "#3e9996", "#191919"],
            font: "Inter", displayFont: "Inter", displayWeight: Font.ExtraBold, displaySize: 96,
            radius: 10, pills: false, panelOpacity: 1, borderWidth: 2, surfaceGlow: false,
            hardShadow: 4, shadowColor: "#191919", pressDepth: 3, morphPill: false,
            barBottom: false, barFloating: true, barHeight: 40, barLayout: "comic", numberedWorkspaces: true,
            backdrop: "cream", backdropColors: ["#c7d6ea", "#f5d6be", "#f6e7d4"],
            desktopClock: false, clockStyle: "plain", transitionDefault: "scan", ribbonSkew: -13,
            gapsIn: 6, gapsOut: 12, rounding: 10, borderSize: 2, blur: false, shadow: true, motion: "tactile"
        },
        {
            key: "sekaipop", name: "SekaiPop", mood: "Rich plum bar, framed pop cards",
            light: true,
            background: "#ffffff", surface: "#ffffff", surfaceHigh: "#f4ecfa", outline: "#48326a", frame: "#48326a",
            barSurface: "#2f2242", barText: "#ffffff", barMuted: "#d4c4ea", barFrame: "#48326a",
            bannerTint: "#f5c6e0", bannerSecondary: "#d8c7f4",
            text: "#2f2242", textMuted: "#5e4b7a", textFaint: "#8b78a8",
            accent: "#f488bd", accentText: "#2f2242", accentInk: "#c23b82", secondary: "#8ed6ff", warning: "#f7c259", error: "#e04c73",
            terminal: ["#ffffff", "#d9436b", "#3f9c73", "#c48420", "#457ec7", "#8e59c4", "#3394a6", "#5e4b7a",
                "#9d8db8", "#f0628a", "#54ba8c", "#dea035", "#609ae0", "#aa75de", "#4ab0c2", "#2f2242"],
            font: "Nunito", displayFont: "Nunito", displayWeight: Font.ExtraBold, displaySize: 92,
            radius: 16, pills: true, panelOpacity: 0.96, borderWidth: 2, surfaceGlow: false,
            hardShadow: 4, shadowColor: "#6e4f9e", pressDepth: 2, morphPill: true,
            barBottom: false, barFloating: true, barHeight: 38, barLayout: "left-rail", numberedWorkspaces: false,
            backdrop: "sekaipop", backdropColors: ["#ffd2ea", "#c6ecff", "#e6d4ff", "#48326a"],
            desktopClock: true, clockStyle: "flip", transitionDefault: "contagion", ribbonSkew: -14,
            gapsIn: 6, gapsOut: 14, rounding: 16, borderSize: 2, blur: false, shadow: true, motion: "spring"
        },
        {
            key: "higan", name: "Higan", mood: "Warm dusk hearth and petals",
            light: false,
            background: "#262223", surface: "#322d2e", surfaceHigh: "#40393a", outline: "#574d4d", frame: "#574d4d",
            barSurface: "", barText: "", barMuted: "", barFrame: "",
            bannerTint: "#40393a", bannerSecondary: "#322d2e",
            text: "#f6eadc", textMuted: "#d6c5b6", textFaint: "#9c8c82",
            accent: "#f07452", accentText: "#260f07", accentInk: "#f07452", secondary: "#e9c9a0", warning: "#f0b860", error: "#ff6b6b",
            terminal: ["#322d2e", "#f0564a", "#a9b97a", "#f0b860", "#8fa8c8", "#d98fa0", "#8fbfb0", "#d6c5b6",
                "#6b5f5d", "#ff7b6e", "#c2d292", "#ffd08a", "#adc3e0", "#f0aab8", "#abd8ca", "#f6eadc"],
            font: "Nunito", displayFont: "Fraunces", displayWeight: Font.Normal, displaySize: 102,
            radius: 20, pills: true, panelOpacity: 0.84, borderWidth: 1, surfaceGlow: true,
            hardShadow: 0, shadowColor: "#000000", pressDepth: 0, morphPill: false,
            barBottom: true, barFloating: true, barHeight: 40, barLayout: "bottom-dock", numberedWorkspaces: false,
            backdrop: "petals", backdropColors: ["#32292b", "#f06652"],
            desktopClock: true, clockStyle: "card", transitionDefault: "scan", ribbonSkew: -12,
            gapsIn: 7, gapsOut: 14, rounding: 18, borderSize: 0, blur: true, shadow: true, motion: "spring"
        },
        {
            key: "tsuki", name: "Tsuki", mood: "Tactical monochrome editorial",
            light: tsukiPalette.light,
            background: tsukiPalette.background, surface: tsukiPalette.surface, surfaceHigh: tsukiPalette.surfaceHigh,
            outline: tsukiPalette.outline, frame: tsukiPalette.frame,
            barSurface: "", barText: "", barMuted: "", barFrame: "",
            bannerTint: tsukiPalette.surfaceHigh, bannerSecondary: tsukiPalette.surface,
            text: tsukiPalette.text, textMuted: tsukiPalette.textMuted, textFaint: tsukiPalette.textFaint,
            accent: tsukiPalette.accent, accentText: tsukiPalette.accentText, accentInk: tsukiPalette.accent, secondary: tsukiPalette.secondary,
            warning: tsukiPalette.warning, error: tsukiPalette.error,
            terminal: tsukiPalette.terminal,
            font: "JetBrainsMono Nerd Font", displayFont: "Departure Mono", displayWeight: Font.Normal, displaySize: 106,
            radius: 0, pills: false, panelOpacity: 0.96, borderWidth: 1, surfaceGlow: false,
            hardShadow: 0, shadowColor: "#000000", pressDepth: 0, morphPill: false,
            barBottom: true, barFloating: false, barHeight: 30, barLayout: "tactical", numberedWorkspaces: true,
            backdrop: "reticle", backdropColors: tsukiPalette.backdropColors,
            desktopClock: true, clockStyle: "tactical", transitionDefault: "scan", ribbonSkew: -6,
            gapsIn: 2, gapsOut: 4, rounding: 0, borderSize: 1, blur: false, shadow: false, motion: "snap"
        }
    ]
    readonly property var rice: rices.find(candidate => candidate.key === Settings.rice) ?? rices[0]

    readonly property bool light: rice.light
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
    readonly property color text: rice.text
    readonly property color textMuted: rice.textMuted
    readonly property color textFaint: rice.textFaint
    readonly property bool accentFromWallpaper: Settings.accentFromWallpaper && Wallpapers.hasAccent
    readonly property color accent: accentFromWallpaper
        ? Qt.hsla(Wallpapers.accent.hslHue, Math.max(Wallpapers.accent.hslSaturation, 0.55), light ? 0.74 : 0.70, 1)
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
    readonly property int pressDepth: rice.pressDepth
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
    readonly property int barHeight: rice.barHeight
    readonly property int barWidth: 54
    readonly property int barInset: rice.barFloating ? 8 : 0
    readonly property bool barIsLeftRail: rice.barLayout === "left-rail"

    readonly property int durationFast: rice.motion === "snap" ? 110 : 140
    readonly property int duration: rice.motion === "snap" ? 140 : 240
    readonly property int durationSlow: rice.motion === "snap" ? 200 : 380
    readonly property int durationColor: 320

    function cycle(delta: int): void {
        Settings.rice = rices[(rices.indexOf(rice) + delta + rices.length) % rices.length].key;
    }
}
