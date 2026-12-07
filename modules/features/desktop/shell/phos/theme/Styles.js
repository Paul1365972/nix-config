.pragma library

var list = [
    {
        key: "studio", name: "Studio", mood: "Smoked glass console, for work",
        font: "Inter", displayFont: "Inter", displayWeight: 300, displaySize: 96,
        radius: 12, pills: true, panelOpacity: 0.84, borderWidth: 1, surfaceGlow: true,
        hardShadow: 0, morphPill: false, comicChips: false,
        barHeight: 32, edgeGap: 4, barGap: 4,
        gaugeWords: ["FULL", "HIGH", "GOOD", "FAIR", "LOW", "CRIT"],
        backdrop: "glow", transitionDefault: "contagion", ribbonSkew: -14,
        gapsIn: 3, gapsOut: 6, rounding: 12, borderSize: 1, blur: true, shadow: true, motion: "smooth",
        moduleFaces: { privacy: "icons" }, widgetFaces: {},
        palettes: ["ember", "harbor", "graphite"],
        defaults: {
            palette: "ember",
            bar: {
                edge: "top", shell: "console",
                zones: {
                    start: ["launcher", "hub", "workspaces", "title"],
                    before: ["voice"],
                    center: ["clock"],
                    after: ["activity", "media"],
                    end: ["privacy", "tray", "inputMode", "status", "power"]
                }
            },
            dock: false,
            widgets: {}
        }
    },
    {
        key: "bruteon", name: "Bruteon", mood: "Crisp ink cards, hard shadows",
        font: "Inter", displayFont: "Inter", displayWeight: 800, displaySize: 96,
        radius: 10, pills: false, panelOpacity: 1, borderWidth: 2, surfaceGlow: false,
        hardShadow: 3, morphPill: false, comicChips: true,
        barHeight: 34, edgeGap: 5, barGap: 5,
        gaugeWords: ["FULL", "STRONG", "STEADY", "HALF", "LOW", "EMPTY"],
        backdrop: "cream", transitionDefault: "scan", ribbonSkew: -13,
        gapsIn: 4, gapsOut: 8, rounding: 10, borderSize: 2, blur: false, shadow: true, motion: "tactile",
        moduleFaces: { workspaces: "numbers" }, widgetFaces: { picture: "polaroid" },
        palettes: ["cream", "blueprint", "midnight"],
        defaults: {
            palette: "cream",
            bar: {
                edge: "top", shell: "islands",
                zones: {
                    start: ["launcher", "hub", "workspaces", "title"],
                    before: ["voice"],
                    center: ["clock"],
                    after: ["activity", "media"],
                    end: ["privacy", "tailscale", "tray", "inputMode", "status", "power"]
                }
            },
            dock: false,
            widgets: {}
        }
    },
    {
        key: "sekaipop", name: "SekaiPop", mood: "Pop pills, editable widget stage",
        font: "Nunito", displayFont: "Nunito", displayWeight: 800, displaySize: 92,
        radius: 16, pills: true, panelOpacity: 1, borderWidth: 2, surfaceGlow: false,
        hardShadow: 3, morphPill: true, comicChips: false,
        barHeight: 34, edgeGap: 4, barGap: 5,
        gaugeWords: ["ALL PERFECT", "PERFECT", "GREAT", "GOOD", "BAD", "MISS"],
        backdrop: "sekaipop", transitionDefault: "contagion", ribbonSkew: -14,
        gapsIn: 4, gapsOut: 8, rounding: 16, borderSize: 2, blur: false, shadow: true, motion: "spring",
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
                    start: ["launcher", "hub", "workspaceLabel", "tray"],
                    before: ["voice"],
                    center: ["weather", "workspaces", "clock"],
                    after: ["activity", "media"],
                    end: ["privacy", "inputMode", "battery", "status", "power"]
                }
            },
            dock: true,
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
        key: "higan", name: "Higan", mood: "Warm dusk hearth and petals",
        font: "Nunito", displayFont: "Fraunces", displayWeight: 400, displaySize: 102,
        radius: 18, pills: true, panelOpacity: 0.86, borderWidth: 1, surfaceGlow: true,
        hardShadow: 0, morphPill: false, comicChips: false,
        barHeight: 34, edgeGap: 5, barGap: 5,
        gaugeWords: ["FULL", "HIGH", "GOOD", "FAIR", "LOW", "CRIT"],
        backdrop: "petals", transitionDefault: "scan", ribbonSkew: -12,
        gapsIn: 4, gapsOut: 8, rounding: 16, borderSize: 0, blur: true, shadow: true, motion: "spring",
        moduleFaces: { workspaces: "icons" }, widgetFaces: { picture: "polaroid" },
        palettes: ["dusk", "wisteria", "matcha"],
        defaults: {
            palette: "dusk",
            bar: {
                edge: "bottom", shell: "islands",
                zones: {
                    start: ["launcher", "hub", "workspaces", "title"],
                    before: ["voice"],
                    center: ["clock"],
                    after: ["activity", "media"],
                    end: ["privacy", "tray", "inputMode", "status", "power"]
                }
            },
            dock: false,
            widgets: { plainClock: { visible: true } }
        }
    },
    {
        key: "tsuki", name: "Tsuki", mood: "Tactical monochrome editorial",
        font: "JetBrainsMono Nerd Font", displayFont: "Departure Mono", displayWeight: 400, displaySize: 106,
        radius: 0, pills: false, panelOpacity: 1, borderWidth: 1, surfaceGlow: false,
        hardShadow: 0, morphPill: false, comicChips: false,
        barHeight: 28, edgeGap: 4, barGap: 2,
        gaugeWords: ["MAX", "NOMINAL", "STABLE", "DRAIN", "LOW", "FAIL"],
        backdrop: "reticle", transitionDefault: "scan", ribbonSkew: -6,
        gapsIn: 2, gapsOut: 4, rounding: 0, borderSize: 1, blur: false, shadow: false, motion: "snap",
        moduleFaces: { workspaces: "numbers" }, widgetFaces: { plainClock: "tactical" },
        palettes: ["noir", "parchment", "phosphor"],
        defaults: {
            palette: "noir",
            bar: {
                edge: "bottom", shell: "flat",
                zones: {
                    start: ["launcher", "hub", "workspaces", "title"],
                    before: ["voice"],
                    center: ["clock"],
                    after: ["activity", "media"],
                    end: ["privacy", "tray", "metrics", "inputMode", "status", "power"]
                }
            },
            dock: false,
            widgets: { plainClock: { visible: true } }
        }
    }
];

function find(key) {
    return list.find(style => style.key === key) || list[0];
}
