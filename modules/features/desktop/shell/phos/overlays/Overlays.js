.pragma library

var list = [
    { name: "launcher", component: "Launcher" },
    { name: "bento", component: "BentoHub" },
    { name: "clipboard", component: "Clipboard" },
    { name: "wallpapers", component: "WallpaperPicker" },
    { name: "session", component: "SessionMenu" },
    { name: "shortcuts", component: "Shortcuts" },
    { name: "keybinds", component: "KeybindEditor" },
    { name: "overview", component: "Overview" },
    { name: "displays", component: "DisplaysEditor" },
    { name: "displayMode", component: "DisplayModeSwitcher" },
    { name: "edit", component: "EditDesktop", folder: "edit" },
    { name: "menu", component: "DesktopMenu", always: true },
    { name: "notifications", component: "NotificationPopups", always: true },
    { name: "osd", component: "Osd", always: true },
    { name: "polkit", component: "PolkitDialog", always: true },
    { name: "sharePicker", component: "SharePicker", always: true },
    { name: "displayConfirm", component: "DisplayConfirm", always: true },
    { name: "recording", component: "RecordingIndicator", always: true },
    { name: "shelf", component: "ShelfTray", always: true }
];
