.pragma library

var list = [
    {
        id: "visualizer", label: "Visualizer", icon: "graphic_eq", component: "VisualizerWidget", width: 1576, height: 220,
        anchor: { x: "center", y: "end" }, offset: { x: 0, y: 16 },
        faces: [
            { key: "auto", label: "Auto" },
            { key: "highway", label: "Highway" },
            { key: "phosphor", label: "Phosphor" },
            { key: "ribbons", label: "Ribbons" },
            { key: "bars", label: "Bars" },
            { key: "wave", label: "Wave" },
            { key: "ring", label: "Ring" }
        ],
        options: [
            {
                key: "span", label: "Width", type: "choice", default: "full", faces: ["ribbons", "bars", "wave"],
                choices: [{ key: "full", label: "Full" }, { key: "half", label: "Half" }, { key: "third", label: "Third" }]
            },
            {
                key: "height", label: "Height", type: "choice", default: "regular",
                choices: [{ key: "slim", label: "Slim" }, { key: "regular", label: "Regular" }, { key: "tall", label: "Tall" }]
            },
            {
                key: "grows", label: "Grows", type: "choice", default: "up", faces: ["ribbons", "bars"],
                choices: [{ key: "up", label: "Up" }, { key: "down", label: "Down" }]
            },
            {
                key: "sensitivity", label: "Sensitivity", type: "choice", default: "normal",
                choices: [{ key: "calm", label: "Calm" }, { key: "normal", label: "Normal" }, { key: "lively", label: "Lively" }]
            },
            {
                key: "bars", label: "Bars", type: "choice", default: "32", faces: ["bars", "ring"],
                choices: [{ key: "16", label: "16" }, { key: "32", label: "32" }, { key: "48", label: "48" }, { key: "64", label: "64" }]
            }
        ]
    },
    {
        id: "weather", label: "Weather", icon: "partly_cloudy_day", component: "WeatherWidget", width: 300, height: 248,
        anchor: { x: "start", y: "start" }, offset: { x: 28, y: 22 }
    },
    {
        id: "calendar", label: "Calendar", icon: "calendar_month", component: "CalendarWidget", width: 300, height: 226,
        anchor: { x: "start", y: "start" }, offset: { x: 28, y: 286 }
    },
    {
        id: "palette", label: "Palette", icon: "palette", component: "PaletteWidget", width: 300, height: 158,
        anchor: { x: "start", y: "start" }, offset: { x: 28, y: 528 }
    },
    {
        id: "user", label: "Profile & Stats", icon: "person", component: "UserCardWidget", width: 320, height: 164,
        anchor: { x: "end", y: "start" }, offset: { x: 28, y: 22 }
    },
    {
        id: "clock", label: "Flip Clock", icon: "schedule", component: "ClockWidget", width: 320, height: 184,
        anchor: { x: "end", y: "start" }, offset: { x: 28, y: 202 },
        options: [{ key: "week", label: "Week strip", type: "bool", default: true }]
    },
    {
        id: "todo", label: "To-Do List", icon: "checklist", component: "TodoWidget", width: 320, height: 246,
        anchor: { x: "end", y: "start" }, offset: { x: 28, y: 402 }
    },
    {
        id: "plainClock", label: "Classic Clock", icon: "access_time", component: "PlainClockWidget", width: 340, height: 186,
        anchor: { x: "start", y: "end" }, offset: { x: 44, y: 30 },
        faces: [
            { key: "classic", label: "Classic" },
            { key: "tactical", label: "Tactical" }
        ],
        options: [
            { key: "weather", label: "Weather", type: "bool", default: true },
            { key: "media", label: "Now playing", type: "bool", default: true }
        ]
    },
    {
        id: "tailscale", label: "Tailnet", icon: "hub", component: "TailscaleWidget", width: 300, height: 272,
        anchor: { x: "start", y: "start" }, offset: { x: 356, y: 22 }
    },
    {
        id: "deploy", label: "Deploy", icon: "rocket_launch", component: "DeployWidget", width: 300, height: 102,
        anchor: { x: "start", y: "start" }, offset: { x: 356, y: 310 }
    },
    {
        id: "screenTime", label: "Screen Time", icon: "hourglass_top", component: "ScreenTimeWidget", width: 300, height: 192,
        anchor: { x: "center", y: "start" }, offset: { x: 22, y: 22 }
    },
    {
        id: "lyrics", label: "Lyrics (lrclib.net)", icon: "lyrics", component: "LyricsWidget", width: 340, height: 214,
        anchor: { x: "center", y: "start" }, offset: { x: 42, y: 230 },
        faces: [
            { key: "verse", label: "Verse" },
            { key: "line", label: "Single line" }
        ],
        options: [{ key: "lookup", label: "Look up on lrclib.net", type: "bool", default: false }]
    },
    {
        id: "notes", label: "Sticky Notes", icon: "sticky_note_2", component: "NotesWidget", width: 424, height: 320,
        anchor: { x: "center", y: "start" }, offset: { x: -232, y: 460 },
        options: [
            {
                key: "size", label: "Board", type: "choice", default: "medium",
                choices: [{ key: "small", label: "Small" }, { key: "medium", label: "Medium" }, { key: "large", label: "Large" }]
            }
        ]
    },
    {
        id: "picture", label: "Picture Frame", icon: "image", component: "PictureWidget", width: 312, height: 237,
        anchor: { x: "center", y: "start" }, offset: { x: 152, y: 460 },
        faces: [
            { key: "plain", label: "Plain" },
            { key: "polaroid", label: "Polaroid" },
            { key: "tape", label: "Tape" }
        ],
        options: [
            { key: "fit", label: "Picture", type: "choice", default: "crop", choices: [{ key: "crop", label: "Fill" }, { key: "fit", label: "Whole" }] },
            {
                key: "shape", label: "Shape", type: "choice", default: "landscape",
                choices: [{ key: "landscape", label: "Wide" }, { key: "portrait", label: "Tall" }, { key: "square", label: "Square" }]
            },
            {
                key: "size", label: "Size", type: "choice", default: "medium",
                choices: [{ key: "small", label: "S" }, { key: "medium", label: "M" }, { key: "large", label: "L" }]
            },
            { key: "caption", label: "Caption", type: "bool", default: true, faces: ["polaroid"] },
            { key: "slideshow", label: "Slideshow", type: "bool", default: false },
            { key: "minutes", label: "Minutes each", type: "number", default: 5, min: 1, max: 120 }
        ]
    }
];

function find(id) {
    return list.find(widget => widget.id === id);
}
