.pragma library

var list = [
    {
        id: "protonVpn", label: "Proton VPN", icon: "vpn_lock",
        connectionPattern: "^ProtonVPN|:proton0:",
        quiet: true,
        launchCommand: ["protonvpn-app"]
    },
    {
        id: "synologyDrive", label: "Synology Drive", icon: "cloud_sync",
        userUnits: ["synology-drive.service"]
    },
    {
        id: "sunshine", label: "Sunshine", icon: "cast",
        userUnits: ["sunshine.service"],
        activity: { runtimeFile: "sunshine-session", label: "Streaming to a client" }
    },
    {
        id: "mailBridge", label: "Proton Mail Bridge", icon: "mail_lock",
        userUnits: ["protonmail-bridge.service"]
    },
    {
        id: "activityWatch", label: "ActivityWatch", icon: "monitoring",
        userUnits: ["activitywatch.service", "activitywatch-watcher-awatcher.service"]
    }
];
