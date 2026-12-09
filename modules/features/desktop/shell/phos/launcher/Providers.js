.pragma library

var list = [
    { key: "apps", component: "AppsProvider", prefix: "", boost: 12 },
    {
        key: "windows", component: "WindowsProvider", prefix: "@", boost: 8,
        label: "Windows", icon: "select_window", placeholder: "Switch to a window   ·   Shift+Enter brings it here"
    },
    { key: "actions", component: "ActionsProvider", prefix: "", boost: 4 },
    { key: "timers", component: "TimerProvider", prefix: "", boost: 0 },
    {
        key: "calculate", component: "CalculateProvider", prefix: "=",
        label: "Calculate", icon: "calculate", placeholder: "Calculate   ·   Enter copies the result"
    },
    {
        key: "run", component: "RunProvider", prefix: ">",
        label: "Run", icon: "terminal", placeholder: "Run a command in a terminal"
    },
    {
        key: "projects", component: "ProjectsProvider", prefix: "/",
        label: "Projects", icon: "folder_code", placeholder: "Open a project   ·   Shift+Enter opens a terminal there"
    },
    {
        key: "clipboard", component: "ClipboardProvider", prefix: "#",
        label: "Clipboard", icon: "content_paste", placeholder: "Search the clipboard   ·   Enter pastes, Shift+Enter only copies, Shift+Delete removes",
        removal: true, leadingWidth: 56
    },
    {
        key: "emoji", component: "EmojiProvider", prefix: ":",
        label: "Emoji", icon: "mood", placeholder: "Search emoji   ·   Enter types it, Shift+Enter only copies", columns: 10
    }
];

var prefixed = list.filter(provider => provider.prefix !== "");

function asked(query) {
    return prefixed.find(provider => query.startsWith(provider.prefix)) || null;
}
