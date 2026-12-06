.pragma library

var groups = [
    {
        key: "plum", name: "Plum Pop", shortName: "Plum",
        border: "#48326a", deep: "#2f2242", shadow: "#6e4f9e",
        a: "#f488bd", b: "#8ed6ff", ink: "#c23b82",
        banner: "#f5c6e0", bannerAlt: "#d8c7f4", surfaceHigh: "#f4ecfa",
        darkSurface: "#1d142c", darkHigh: "#2c2040", darkBorder: "#d8c7f4",
        backdrop: ["#ffd2ea", "#c6ecff", "#e6d4ff", "#48326a"]
    },
    {
        key: "vs", name: "Virtual Singer", shortName: "VS",
        border: "#0f3d4c", deep: "#0a2a36", shadow: "#2b6e82",
        a: "#4ce6c8", b: "#7ad7ff", ink: "#0e8a78",
        banner: "#c4f6eb", bannerAlt: "#cdeeff", surfaceHigh: "#eaf8fa",
        darkSurface: "#0b242e", darkHigh: "#133544", darkBorder: "#9fece0",
        backdrop: ["#ccf8ef", "#cdeeff", "#e2f5ff", "#0f3d4c"]
    },
    {
        key: "ln", name: "Leo/need", shortName: "L/n",
        border: "#1d356b", deep: "#132349", shadow: "#3a5ca8",
        a: "#6da4ff", b: "#a5c8ff", ink: "#2a5ec4",
        banner: "#cfe0ff", bannerAlt: "#dce8ff", surfaceHigh: "#edf3ff",
        darkSurface: "#101c38", darkHigh: "#1a2b52", darkBorder: "#b7d0ff",
        backdrop: ["#d6e6ff", "#c4dcff", "#e6efff", "#1d356b"]
    },
    {
        key: "mmj", name: "MORE MORE JUMP!", shortName: "MMJ",
        border: "#1e5438", deep: "#123824", shadow: "#3d8760",
        a: "#7be39f", b: "#ffe28a", ink: "#23804a",
        banner: "#ccf5d9", bannerAlt: "#fff1bf", surfaceHigh: "#eefbf2",
        darkSurface: "#0e291c", darkHigh: "#183e2c", darkBorder: "#a8f0c2",
        backdrop: ["#d4fae0", "#fff5cc", "#e4f9ea", "#1e5438"]
    },
    {
        key: "vbs", name: "Vivid BAD SQUAD", shortName: "VBS",
        border: "#5c1b36", deep: "#3b1022", shadow: "#96345c",
        a: "#ff6696", b: "#ffb168", ink: "#c7285c",
        banner: "#ffd1e0", bannerAlt: "#ffe1c4", surfaceHigh: "#fdf0f4",
        darkSurface: "#2b0d1a", darkHigh: "#421629", darkBorder: "#ffabc6",
        backdrop: ["#ffd4e2", "#ffe2c7", "#ffe9f0", "#5c1b36"]
    },
    {
        key: "wxs", name: "Wonderlands×Showtime", shortName: "WxS",
        border: "#633812", deep: "#40230a", shadow: "#a36324",
        a: "#ffaa4c", b: "#ffd966", ink: "#bf630d",
        banner: "#ffe2bd", bannerAlt: "#fff1bd", surfaceHigh: "#fff7eb",
        darkSurface: "#2e1908", darkHigh: "#47290f", darkBorder: "#ffd49e",
        backdrop: ["#ffe5c4", "#fff3c2", "#ffefd9", "#633812"]
    },
    {
        key: "n25", name: "Nightcord at 25:00", shortName: "N25",
        border: "#342459", deep: "#20153a", shadow: "#624b99",
        a: "#b596ff", b: "#f096d6", ink: "#6942c4",
        banner: "#e2d6ff", bannerAlt: "#f7d4ee", surfaceHigh: "#f4f0ff",
        darkSurface: "#170f2b", darkHigh: "#251a42", darkBorder: "#d2c2ff",
        backdrop: ["#e4d9ff", "#f8d8f0", "#eee8ff", "#342459"]
    }
];

function find(key) {
    for (var i = 0; i < groups.length; i++) {
        if (groups[i].key === key)
            return groups[i];
    }
    return groups[0];
}
