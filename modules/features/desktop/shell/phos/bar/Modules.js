.pragma library

var list = [
    { id: "launcher", label: "Launcher", icon: "apps", component: "LauncherChip", panel: "launcher" },
    { id: "hub", label: "Hub", icon: "dashboard", component: "HubChip", panel: "bento" },
    { id: "workspaces", label: "Workspaces", icon: "grid_view", component: "WorkspacesChip" },
    { id: "workspaceLabel", label: "Workspace name", icon: "label", component: "WorkspaceLabel" },
    { id: "title", label: "Window title", icon: "title", component: "Title", elastic: true },
    { id: "voice", label: "Voice", icon: "headset_mic", component: "VoiceChip", panel: "voice" },
    { id: "clock", label: "Clock", icon: "schedule", component: "ClockChip", panel: "calendar" },
    { id: "weather", label: "Weather", icon: "partly_cloudy_day", component: "WeatherChip", panel: "weather" },
    { id: "media", label: "Media", icon: "music_note", component: "MediaChip", panel: "media", elastic: true },
    { id: "tray", label: "Tray", icon: "extension", component: "TrayChip" },
    { id: "status", label: "Status", icon: "tune", component: "StatusChip", panel: "settings" },
    { id: "battery", label: "Battery", icon: "battery_full", component: "BatteryChip", panel: "battery" },
    { id: "metrics", label: "Metrics", icon: "monitoring", component: "MetricsChip" },
    { id: "power", label: "Power", icon: "power_settings_new", component: "PowerChip", panel: "session" }
];

function find(id) {
    return list.find(module => module.id === id);
}
