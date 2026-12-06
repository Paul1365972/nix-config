.pragma library
.import "SekaiGroups.js" as SekaiGroups

var derived = {
    barSurface: "", barText: "", barMuted: "", barFrame: "",
    bannerInk: "", powerTint: "", shadowColor: "#000000"
};

var curated = [
    {
        key: "ember", name: "Ember", light: false,
        background: "#131210", surface: "#1c1a17", surfaceHigh: "#27231e", outline: "#3a352f", frame: "#3a352f",
        bannerTint: "#27231e", bannerSecondary: "#1c1a17",
        text: "#f5f1ea", textMuted: "#cdc5b8", textFaint: "#8f877b",
        accent: "#ec6f98", accentText: "#1f0e15", accentInk: "#ec6f98", secondary: "#6398f7", warning: "#e3a33b", error: "#f06068",
        terminal: ["#1c1a17", "#f06068", "#38bd8f", "#e3a33b", "#6398f7", "#ec6f98", "#3bb0ca", "#cdc5b8",
            "#4a443c", "#ff8088", "#5fd4a8", "#f0bd62", "#86b0ff", "#f48fb1", "#67c8dd", "#f5f1ea"],
        backdropColors: ["#ec6f98", "#e3a33b", "#6398f7"]
    },
    {
        key: "harbor", name: "Harbor", light: false,
        background: "#10141a", surface: "#171d26", surfaceHigh: "#212a36", outline: "#33404f", frame: "#33404f",
        bannerTint: "#212a36", bannerSecondary: "#171d26",
        text: "#eaf0f7", textMuted: "#bcc8d6", textFaint: "#7f8d9e",
        accent: "#63c5ea", accentText: "#06202c", accentInk: "#63c5ea", secondary: "#a99cf5", warning: "#e6b455", error: "#f0717a",
        terminal: ["#171d26", "#f0717a", "#5fcf9f", "#e6b455", "#6ea8f5", "#b49cf5", "#63c5ea", "#bcc8d6",
            "#3d4a5a", "#ff8f97", "#82e0b8", "#f2cb7c", "#93c0ff", "#cbb8ff", "#8bd9f5", "#eaf0f7"],
        backdropColors: ["#3f8fd9", "#8a7fe0", "#63c5ea"]
    },
    {
        key: "graphite", name: "Graphite", light: false,
        background: "#121212", surface: "#1a1a1a", surfaceHigh: "#252525", outline: "#3a3a3a", frame: "#3a3a3a",
        bannerTint: "#252525", bannerSecondary: "#1a1a1a",
        text: "#f2f2f2", textMuted: "#c4c4c4", textFaint: "#878787",
        accent: "#b4e37a", accentText: "#14200a", accentInk: "#b4e37a", secondary: "#8ab4f8", warning: "#e8b65a", error: "#f2706b",
        terminal: ["#1a1a1a", "#f2706b", "#9ad66f", "#e8b65a", "#7fa8f0", "#c792ea", "#6fcfd6", "#c4c4c4",
            "#4a4a4a", "#ff8f8a", "#b4e37a", "#f5cd80", "#a3c2ff", "#dcb0f7", "#93e3e8", "#f2f2f2"],
        backdropColors: ["#7a8494", "#b4e37a", "#5d6b82"]
    },
    {
        key: "cream", name: "Cream", light: true,
        background: "#f6f0e8", surface: "#fffaf3", surfaceHigh: "#ece2d5", outline: "#191919", frame: "#191919",
        barSurface: "#f6f0e8", barText: "#191919", barMuted: "#4a433d", barFrame: "#191919",
        bannerTint: "#f9b58a", bannerSecondary: "#d9c5f7", powerTint: "#f5b8cb",
        text: "#191919", textMuted: "#4a433d", textFaint: "#786e65",
        accent: "#bce39e", accentText: "#191919", accentInk: "#36692b", secondary: "#f9b58a", warning: "#f5c26b", error: "#e05252",
        shadowColor: "#191919",
        terminal: ["#fffaf3", "#c94242", "#47823a", "#a87018", "#3b6ea5", "#7a4ca0", "#2f7d7a", "#4a433d",
            "#8a8076", "#e05a5a", "#5ca34c", "#c98924", "#5089c6", "#9562bd", "#3e9996", "#191919"],
        backdropColors: ["#c7d6ea", "#f5d6be", "#f6e7d4"]
    },
    {
        key: "blueprint", name: "Blueprint", light: true,
        background: "#edf2f8", surface: "#fbfdff", surfaceHigh: "#dce5f0", outline: "#16181d", frame: "#16181d",
        barSurface: "#edf2f8", barText: "#16181d", barMuted: "#434a55", barFrame: "#16181d",
        bannerTint: "#ffd66b", bannerSecondary: "#b9d4ff", powerTint: "#ff9fb2",
        text: "#16181d", textMuted: "#434a55", textFaint: "#687080",
        accent: "#9ec5ff", accentText: "#16181d", accentInk: "#2456b8", secondary: "#ffd66b", warning: "#f5b942", error: "#d94a47",
        shadowColor: "#16181d",
        terminal: ["#fbfdff", "#c43d3d", "#2f7d4f", "#9a6a12", "#2456b8", "#7a45b0", "#1f7a85", "#434a55",
            "#8a93a0", "#e0524f", "#3f9c66", "#c08a1f", "#3d74dc", "#9660d0", "#2c98a5", "#16181d"],
        backdropColors: ["#c9dcff", "#ffe7ad", "#edf2f8"]
    },
    {
        key: "midnight", name: "Midnight", light: false,
        background: "#1c1b22", surface: "#26252e", surfaceHigh: "#34323f", outline: "#f1e9da", frame: "#f1e9da",
        barSurface: "#1c1b22", barText: "#f6f0e4", barMuted: "#cfc7b8", barFrame: "#f1e9da",
        bannerTint: "#f9b58a", bannerSecondary: "#c9b3f5", bannerInk: "#191919", powerTint: "#f59ab5",
        text: "#f6f0e4", textMuted: "#cfc7b8", textFaint: "#9c9588",
        accent: "#c6f06d", accentText: "#191919", accentInk: "#c6f06d", secondary: "#8fd3ff", warning: "#f5c26b", error: "#ff6b6b",
        shadowColor: "#08080a",
        terminal: ["#26252e", "#ff6b6b", "#a8d672", "#f5c26b", "#7fb6f5", "#c9a3f5", "#6fd3c8", "#cfc7b8",
            "#5a576c", "#ff8f8f", "#c6f06d", "#ffd98f", "#a6cdff", "#dcc2ff", "#96e6dc", "#f6f0e4"],
        backdropColors: ["#3d3160", "#5c3345", "#1c1b22"]
    },
    {
        key: "dusk", name: "Dusk", light: false,
        background: "#262223", surface: "#322d2e", surfaceHigh: "#40393a", outline: "#574d4d", frame: "#574d4d",
        bannerTint: "#40393a", bannerSecondary: "#322d2e",
        text: "#f6eadc", textMuted: "#d6c5b6", textFaint: "#9c8c82",
        accent: "#f07452", accentText: "#260f07", accentInk: "#f07452", secondary: "#e9c9a0", warning: "#f0b860", error: "#ff6b6b",
        terminal: ["#322d2e", "#f0564a", "#a9b97a", "#f0b860", "#8fa8c8", "#d98fa0", "#8fbfb0", "#d6c5b6",
            "#6b5f5d", "#ff7b6e", "#c2d292", "#ffd08a", "#adc3e0", "#f0aab8", "#abd8ca", "#f6eadc"],
        backdropColors: ["#32292b", "#f06652"]
    },
    {
        key: "wisteria", name: "Wisteria", light: false,
        background: "#1e1d2b", surface: "#282739", surfaceHigh: "#353349", outline: "#4c4a66", frame: "#4c4a66",
        bannerTint: "#353349", bannerSecondary: "#282739",
        text: "#ece8f5", textMuted: "#c5bfd8", textFaint: "#908aa8",
        accent: "#b79cf0", accentText: "#1a1230", accentInk: "#b79cf0", secondary: "#f0b8c8", warning: "#f0c674", error: "#ff7a85",
        terminal: ["#282739", "#ff7a85", "#a6d39a", "#f0c674", "#8fb0f0", "#c9a6f5", "#8fd0d8", "#c5bfd8",
            "#5c5a7a", "#ff9aa3", "#c0e6b5", "#ffdb99", "#adc6ff", "#dcc2ff", "#aee3ea", "#ece8f5"],
        backdropColors: ["#242336", "#b08fe8"]
    },
    {
        key: "matcha", name: "Matcha", light: false,
        background: "#1f2420", surface: "#29302a", surfaceHigh: "#363f37", outline: "#4d594e", frame: "#4d594e",
        bannerTint: "#363f37", bannerSecondary: "#29302a",
        text: "#eef0e2", textMuted: "#cdd3bd", textFaint: "#949c86",
        accent: "#b5cf7a", accentText: "#172008", accentInk: "#b5cf7a", secondary: "#e8c99a", warning: "#f0c060", error: "#f27d6b",
        terminal: ["#29302a", "#f27d6b", "#a9c97a", "#f0c060", "#8fb3c9", "#d6a3bf", "#8fcbb5", "#cdd3bd",
            "#5e6c5f", "#ff9c8c", "#c5e092", "#ffd785", "#aecde0", "#ebbcd5", "#aae0cc", "#eef0e2"],
        backdropColors: ["#252c26", "#eeb0bf"]
    },
    {
        key: "noir", name: "Noir", light: false,
        background: "#09090b", surface: "#111216", surfaceHigh: "#1c1e24", outline: "#3a3e48", frame: "#f0f0f0",
        bannerTint: "#1c1e24", bannerSecondary: "#111216",
        text: "#f4f4f4", textMuted: "#bdbdbd", textFaint: "#7a7a7a",
        accent: "#f4f4f4", accentText: "#09090b", accentInk: "#f4f4f4", secondary: "#9ca3af", warning: "#e8d27a", error: "#ff5c5c",
        terminal: ["#111216", "#ff5c5c", "#b5d6a7", "#e8d27a", "#9db8d9", "#cfa8d6", "#a3d4d0", "#bdbdbd",
            "#4d4d4d", "#ff8a8a", "#cfe8c4", "#f3e3a3", "#bdd2ec", "#e3c6e8", "#c2e6e3", "#f4f4f4"],
        backdropColors: ["#09090b", "#f4f4f4", "#7a7a7a"]
    },
    {
        key: "parchment", name: "Parchment", light: true,
        background: "#d5cfb8", surface: "#e4dec8", surfaceHigh: "#ccc5ab", outline: "#6e6858", frame: "#2c2922",
        bannerTint: "#ccc5ab", bannerSecondary: "#e4dec8",
        text: "#2c2922", textMuted: "#544f42", textFaint: "#787262",
        accent: "#2c2922", accentText: "#e4dec8", accentInk: "#2c2922", secondary: "#6e6858", warning: "#a66c1a", error: "#a83228",
        terminal: ["#e4dec8", "#a83228", "#4d6b3c", "#9a6b1f", "#3d5a80", "#7c4a6b", "#3a6b6b", "#544f42",
            "#a8a18c", "#c44536", "#60854b", "#b88228", "#4f72a0", "#995c85", "#4c8787", "#2c2922"],
        backdropColors: ["#d5cfb8", "#2c2922", "#6e6858"]
    },
    {
        key: "phosphor", name: "Phosphor", light: false,
        background: "#050a06", surface: "#0a130c", surfaceHigh: "#122016", outline: "#24402b", frame: "#5dff8f",
        bannerTint: "#122016", bannerSecondary: "#0a130c",
        text: "#c8ffd8", textMuted: "#86d99f", textFaint: "#4f8f63",
        accent: "#5dff8f", accentText: "#04140a", accentInk: "#5dff8f", secondary: "#ffc857", warning: "#ffd75e", error: "#ff6b5e",
        terminal: ["#0a130c", "#ff7a6b", "#5dff8f", "#e6e07a", "#6fc3e8", "#c9a3f0", "#6ff0d0", "#86d99f",
            "#2f5a3c", "#ff9d91", "#8fffb0", "#f5f09a", "#9ad9f5", "#dcc0fa", "#9cf7e0", "#c8ffd8"],
        backdropColors: ["#050a06", "#5dff8f", "#2f7a48"]
    }
].map(palette => Object.assign({}, derived, palette));

function faded(color, opacity) {
    return "#" + Math.round(opacity * 255).toString(16).padStart(2, "0") + color.slice(1);
}

function blended(color, ground, share) {
    return "#" + [1, 3, 5].map(offset => {
        var mixed = parseInt(color.slice(offset, offset + 2), 16) * share + parseInt(ground.slice(offset, offset + 2), 16) * (1 - share);
        return Math.round(mixed).toString(16).padStart(2, "0");
    }).join("");
}

function sekai(group, dark) {
    var line = dark ? group.darkBorder : group.border;
    var ground = dark ? group.darkSurface : "#ffffff";
    return {
        key: dark ? group.key + "-dark" : group.key,
        name: dark ? group.shortName + " Dark" : group.shortName,
        title: group.name,
        light: !dark,
        background: ground, surface: ground, surfaceHigh: dark ? group.darkHigh : group.surfaceHigh,
        outline: line, frame: line,
        barSurface: group.deep, barText: "#ffffff", barMuted: group.bannerAlt, barFrame: line,
        bannerTint: group.banner, bannerSecondary: group.bannerAlt, bannerInk: group.deep, powerTint: group.a,
        text: dark ? "#f8f4ff" : group.deep,
        textMuted: dark ? group.bannerAlt : group.border,
        textFaint: dark ? faded(group.bannerAlt, 0.72) : faded(group.border, 0.65),
        accent: group.a, accentText: group.deep, accentInk: dark ? group.a : group.ink,
        secondary: group.b, warning: "#f7c259", error: "#e04c73",
        shadowColor: dark ? "#07040d" : group.shadow,
        terminal: dark
            ? [group.darkHigh, "#f0628a", "#54ba8c", "#dea035", "#609ae0", "#aa75de", "#4ab0c2", group.bannerAlt,
                blended(group.bannerAlt, ground, 0.45), "#ff86a8", "#74d6a8", "#f5bc58", "#82b6f5", "#c496f5", "#6ccde0", "#f8f4ff"]
            : ["#ffffff", "#d9436b", "#3f9c73", "#c48420", "#457ec7", "#8e59c4", "#3394a6", group.border,
                blended(group.border, ground, 0.5), "#f0628a", "#54ba8c", "#dea035", "#609ae0", "#aa75de", "#4ab0c2", group.deep],
        backdropColors: group.backdrop
    };
}

var list = curated
    .concat(SekaiGroups.groups.map(group => sekai(group, false)))
    .concat(SekaiGroups.groups.map(group => sekai(group, true)));

function find(key) {
    return list.find(palette => palette.key === key) || list[0];
}
