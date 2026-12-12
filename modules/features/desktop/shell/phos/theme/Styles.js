.pragma library

var list = [
    {
        key: "studio", name: "Studio", mood: "Quiet workspace",
        font: "Inter", displayFont: "Inter", displayWeight: 300, displaySize: 96,
        radius: 12, pills: true, panelOpacity: 0.84, borderWidth: 1, surfaceGlow: true,
        shadowDx: 0, shadowDy: 0, morphPill: false,
        barHeight: 32, edgeGap: 4, barGap: 4,
        visualizer: "bars", artwork: "cover", clock: "plain",
        backdrop: "glow", ribbonSkew: -14,
        gapsIn: 3, gapsOut: 6, rounding: 12, borderSize: 1, blur: true, shadow: true, motion: "smooth", wallpaperTransition: "fade",
        moduleFaces: { privacy: "icons" }, widgetFaces: {},
        palettes: ["ember", "harbor", "graphite"],
        defaults: {
            palette: "ember",
            bar: {
                edge: "top", shell: "console",
                zones: {
                    start: ["launcher", "workspaces", "title"],
                    before: ["voice"],
                    center: ["clock"],
                    after: ["activity", "media"],
                    end: ["privacy", "tray", "inputMode", "status", "power"]
                }
            },
            widgets: {}
        }
    },
    {
        key: "sekaipop", name: "SekaiPop", mood: "Playful stage and pop controls",
        font: "Nunito", displayFont: "Nunito", displayWeight: 800, displaySize: 92,
        radius: 16, pills: true, panelOpacity: 1, borderWidth: 2, surfaceGlow: false,
        shadowDx: 0, shadowDy: 3, morphPill: true,
        barHeight: 34, edgeGap: 4, barGap: 5,
        visualizer: "highway", artwork: "print", clock: "outline",
        backdrop: "sekaipop", ribbonSkew: -14,
        gapsIn: 4, gapsOut: 8, rounding: 16, borderSize: 2, blur: false, shadow: true, motion: "spring", wallpaperTransition: "dots",
        moduleFaces: { workspaces: "numbers", clock: "badge" }, widgetFaces: { picture: "tape" },
        palettes: [
            "plum", "vs", "ln", "mmj", "vbs", "wxs", "n25",
            "plum-dark", "vs-dark", "ln-dark", "mmj-dark", "vbs-dark", "wxs-dark", "n25-dark"
        ],
        defaults: {
            palette: "plum",
            bar: {
                edge: "top", shell: "pills",
                zones: {
                    start: ["launcher", "workspaceLabel", "tray"],
                    before: ["voice"],
                    center: ["weather", "workspaces", "clock"],
                    after: ["activity", "media"],
                    end: ["privacy", "inputMode", "battery", "status", "power"]
                }
            },
            widgets: {
                visualizer: { visible: true },
                weather: { visible: true },
                calendar: { visible: true },
                palette: { visible: true },
                user: { visible: true },
                clock: { visible: true },
                todo: { visible: true }
            }
        }
    },
    {
        key: "higan", name: "Higan", mood: "Warm dusk and drifting petals",
        font: "Nunito", displayFont: "Nunito", displayWeight: 300, displaySize: 96,
        radius: 18, pills: true, panelOpacity: 0.86, borderWidth: 1, surfaceGlow: true,
        shadowDx: 0, shadowDy: 0, morphPill: false,
        barHeight: 34, edgeGap: 5, barGap: 5,
        visualizer: "ribbons", artwork: "sleeve", clock: "light", wallpaper: "higan.jpg",
        backdrop: "petals", ribbonSkew: -12,
        gapsIn: 4, gapsOut: 8, rounding: 16, borderSize: 0, blur: true, shadow: true, motion: "drift", wallpaperTransition: "fade",
        moduleFaces: { workspaces: "icons" }, widgetFaces: { picture: "polaroid" },
        palettes: ["dusk", "wisteria", "matcha"],
        defaults: {
            palette: "dusk",
            bar: {
                edge: "bottom", shell: "islands",
                zones: {
                    start: ["launcher", "workspaces", "title"],
                    before: ["voice"],
                    center: ["clock"],
                    after: ["activity", "media"],
                    end: ["privacy", "tray", "inputMode", "status", "power"]
                }
            },
            widgets: { plainClock: { visible: true } }
        }
    },
    {
        key: "tsuki", name: "Tsuki", mood: "Monochrome instruments",
        font: "JetBrainsMono Nerd Font", displayFont: "Departure Mono", displayWeight: 400, displaySize: 106,
        radius: 0, pills: false, panelOpacity: 1, borderWidth: 1, surfaceGlow: false,
        shadowDx: 0, shadowDy: 0, morphPill: false,
        barHeight: 28, edgeGap: 4, barGap: 2,
        visualizer: "phosphor", artwork: "scope", clock: "digital", wallpaper: "tsuki.png",
        backdrop: "reticle", ribbonSkew: -6,
        gapsIn: 2, gapsOut: 4, rounding: 0, borderSize: 1, blur: false, shadow: false, motion: "snap", wallpaperTransition: "scan",
        moduleFaces: { workspaces: "numbers" }, widgetFaces: { plainClock: "tactical" },
        palettes: ["noir", "parchment", "phosphor"],
        defaults: {
            palette: "noir",
            bar: {
                edge: "bottom", shell: "flat",
                zones: {
                    start: ["launcher", "workspaces", "title"],
                    before: ["voice"],
                    center: ["clock"],
                    after: ["activity", "media"],
                    end: ["privacy", "tray", "metrics", "inputMode", "status", "power"]
                }
            },
            widgets: { plainClock: { visible: true } }
        }
    }
];

function find(key) {
    return list.find(style => style.key === key) || list[0];
}
