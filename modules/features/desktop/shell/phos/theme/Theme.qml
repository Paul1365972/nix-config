pragma Singleton

import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root

    readonly property var rices: [
        {
            key: "studio", name: "Studio", mood: "Quiet and tight, for work",
            background: "#131210", surface: "#1c1a17", surfaceHigh: "#27231e", outline: "#36312a", frame: "#36312a",
            text: "#f5f1ea", textMuted: "#cdc5b8", textFaint: "#8f877b",
            accent: "#ec6f98", accentText: "#1f0e15", secondary: "#6398f7", warning: "#e3a33b", error: "#f06068",
            terminal: ["#1c1a17", "#f06068", "#38bd8f", "#e3a33b", "#6398f7", "#ec6f98", "#3bb0ca", "#cdc5b8",
                "#4a443c", "#ff8088", "#5fd4a8", "#f0bd62", "#86b0ff", "#f48fb1", "#67c8dd", "#f5f1ea"],
            font: "Inter", displayFont: "Inter", displayWeight: Font.Light, displaySize: 96,
            radius: 9, pills: false, panelOpacity: 1,
            barBottom: false, barFloating: false, barHeight: 32, numberedWorkspaces: false,
            backdrop: "glow", backdropColors: ["#ec6f98", "#e3a33b", "#6398f7"], desktopClock: false,
            gapsIn: 3, gapsOut: 6, rounding: 8, borderSize: 1, blur: false, shadow: true, motion: "smooth"
        },
        {
            key: "higan", name: "Higan", mood: "Warm, soft and drifting",
            background: "#262223", surface: "#322d2e", surfaceHigh: "#40393a", outline: "#574d4d", frame: "#574d4d",
            text: "#f6eadc", textMuted: "#d6c5b6", textFaint: "#9c8c82",
            accent: "#f0564a", accentText: "#2a0906", secondary: "#e9c9a0", warning: "#f0b860", error: "#ff7b7b",
            terminal: ["#322d2e", "#f0564a", "#a9b97a", "#f0b860", "#8fa8c8", "#d98fa0", "#8fbfb0", "#d6c5b6",
                "#6b5f5d", "#ff7b6e", "#c2d292", "#ffd08a", "#adc3e0", "#f0aab8", "#abd8ca", "#f6eadc"],
            font: "Nunito", displayFont: "Fraunces", displayWeight: Font.Normal, displaySize: 104,
            radius: 20, pills: true, panelOpacity: 0.84,
            barBottom: false, barFloating: true, barHeight: 40, numberedWorkspaces: false,
            backdrop: "petals", backdropColors: ["#a39a90", "#e8483c"], desktopClock: true,
            gapsIn: 7, gapsOut: 16, rounding: 20, borderSize: 0, blur: true, shadow: true, motion: "spring"
        },
        {
            key: "tsuki", name: "Tsuki", mood: "Black, white and square",
            background: "#000000", surface: "#0b0b0b", surfaceHigh: "#1b1b1b", outline: "#4d4d4d", frame: "#f4f4f4",
            text: "#f4f4f4", textMuted: "#bdbdbd", textFaint: "#7a7a7a",
            accent: "#f4f4f4", accentText: "#000000", secondary: "#bdbdbd", warning: "#e8d27a", error: "#ff5c5c",
            terminal: ["#0b0b0b", "#ff5c5c", "#b5d6a7", "#e8d27a", "#9db8d9", "#cfa8d6", "#a3d4d0", "#bdbdbd",
                "#4d4d4d", "#ff8a8a", "#cfe8c4", "#f3e3a3", "#bdd2ec", "#e3c6e8", "#c2e6e3", "#f4f4f4"],
            font: "JetBrainsMono Nerd Font", displayFont: "Departure Mono", displayWeight: Font.Normal, displaySize: 110,
            radius: 0, pills: false, panelOpacity: 1,
            barBottom: true, barFloating: false, barHeight: 30, numberedWorkspaces: true,
            backdrop: "night", backdropColors: ["#000000", "#f4f4f4", "#7a7a7a"], desktopClock: true,
            gapsIn: 2, gapsOut: 4, rounding: 0, borderSize: 1, blur: false, shadow: false, motion: "none"
        }
    ]
    readonly property var rice: rices.find(candidate => candidate.key === Settings.rice) ?? rices[0]

    readonly property color background: rice.background
    readonly property color surface: rice.surface
    readonly property color surfaceHigh: rice.surfaceHigh
    readonly property color outline: rice.outline
    readonly property color frame: rice.frame
    readonly property color text: rice.text
    readonly property color textMuted: rice.textMuted
    readonly property color textFaint: rice.textFaint
    readonly property bool accentFromWallpaper: Settings.accentFromWallpaper && Wallpapers.hasAccent
    readonly property color accent: accentFromWallpaper
        ? Qt.hsla(Wallpapers.accent.hslHue, Math.max(Wallpapers.accent.hslSaturation, 0.55), 0.72, 1)
        : rice.accent
    readonly property color accentText: accentFromWallpaper ? "#161616" : rice.accentText
    readonly property color secondary: rice.secondary
    readonly property color warning: rice.warning
    readonly property color error: rice.error

    readonly property color panel: Qt.alpha(background, rice.panelOpacity)
    readonly property color hover: Qt.alpha(text, 0.08)
    readonly property color pressed: Qt.alpha(text, 0.14)
    readonly property color scrim: Qt.alpha("#000000", 0.45)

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
    readonly property int radiusLarge: Math.round(radius * 1.5)
    readonly property int radiusFull: rice.pills ? 999 : radiusSmall
    readonly property int barHeight: rice.barHeight
    readonly property int barInset: rice.barFloating ? 8 : 0

    readonly property int durationFast: 140
    readonly property int duration: 240
    readonly property int durationSlow: 400
    readonly property int durationColor: 350

    function cycle(delta: int): void {
        Settings.rice = rices[(rices.indexOf(rice) + delta + rices.length) % rices.length].key;
    }
}
