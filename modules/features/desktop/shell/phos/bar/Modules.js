.pragma library

var hideWhenIdle = { key: "hideWhenIdle", label: "Hide when idle", type: "bool", default: false };

var list = [
    { id: "launcher", label: "Launcher", icon: "apps", component: "LauncherChip", panel: "launcher" },
    { id: "hub", label: "Hub", icon: "dashboard", component: "HubChip", panel: "bento" },
    {
        id: "workspaces", label: "Workspaces", icon: "grid_view", component: "WorkspacesChip", essential: true,
        faces: [
            { key: "dots", label: "Dots" },
            { key: "numbers", label: "Numbers" },
            { key: "icons", label: "Windows" }
        ],
        options: [
            { key: "minimum", label: "Shown at least", type: "number", default: 5, min: 1, max: 10 },
            { key: "icons", label: "Icons each", type: "number", default: 3, min: 1, max: 5, faces: ["icons"] }
        ]
    },
    { id: "workspaceLabel", label: "Workspace name", icon: "label", component: "WorkspaceLabel" },
    {
        id: "title", label: "Window title", icon: "title", component: "Title", elastic: true,
        options: [{ key: "icon", label: "App icon", type: "bool", default: true }]
    },
    {
        id: "voice", label: "Voice", icon: "headset_mic", component: "VoiceChip", panel: "voice", urgent: true,
        options: [hideWhenIdle]
    },
    {
        id: "clock", label: "Clock", icon: "schedule", component: "ClockChip", panel: "calendar", essential: true,
        faces: [
            { key: "full", label: "Date and time" },
            { key: "time", label: "Time" },
            { key: "badge", label: "Badge" }
        ],
        options: [
            { key: "seconds", label: "Seconds", type: "bool", default: false },
            { key: "twelveHour", label: "12-hour", type: "bool", default: false }
        ]
    },
    { id: "weather", label: "Weather", icon: "partly_cloudy_day", component: "WeatherChip", panel: "weather" },
    {
        id: "media", label: "Media", icon: "music_note", component: "MediaChip", panel: "media", elastic: true,
        options: [hideWhenIdle]
    },
    {
        id: "tray", label: "Tray", icon: "extension", component: "TrayChip",
        options: [{ key: "limit", label: "Icons before overflow", type: "number", default: 6, min: 2, max: 12 }]
    },
    { id: "status", label: "Status", icon: "tune", component: "StatusChip", panel: "settings" },
    {
        id: "battery", label: "Battery", icon: "battery_full", component: "BatteryChip", panel: "battery",
        options: [
            { key: "percent", label: "Percentage", type: "bool", default: true },
            { key: "draw", label: "Power draw", type: "bool", default: false }
        ]
    },
    {
        id: "metrics", label: "Metrics", icon: "monitoring", component: "MetricsChip",
        options: [
            {
                key: "readings", label: "Readings", type: "choice", default: "both",
                choices: [
                    { key: "both", label: "CPU and RAM" },
                    { key: "cpu", label: "CPU" },
                    { key: "memory", label: "RAM" }
                ]
            }
        ]
    },
    { id: "power", label: "Power", icon: "power_settings_new", component: "PowerChip", panel: "session" },
    {
        id: "privacy", label: "Privacy", icon: "shield", component: "PrivacyChip", panel: "privacy", urgent: true,
        faces: [
            { key: "named", label: "Icons and app" },
            { key: "icons", label: "Icons" }
        ],
        options: [hideWhenIdle]
    },
    {
        id: "activity", label: "Activity", icon: "motion_photos_on", component: "ActivityChip", urgent: true,
        options: [{ key: "label", label: "Name", type: "bool", default: false }, hideWhenIdle]
    },
    { id: "inputMode", label: "Input mode", icon: "translate", component: "InputModeChip" },
    { id: "tailscale", label: "Tailscale", icon: "hub", component: "TailscaleChip", panel: "tailscale" },
    {
        id: "deploy", label: "Deploy", icon: "rocket_launch", component: "DeployChip", panel: "deploy",
        options: [hideWhenIdle]
    },
    {
        id: "health", label: "Service health", icon: "monitor_heart", component: "HealthChip", panel: "health", urgent: true,
        options: [hideWhenIdle]
    },
    { id: "screenTime", label: "Screen time", icon: "hourglass_top", component: "ScreenTimeChip", panel: "screenTime" },
    { id: "equalizer", label: "Equalizer", icon: "equalizer", component: "EqualizerChip", panel: "equalizer" }
];

function find(id) {
    return list.find(module => module.id === id);
}
