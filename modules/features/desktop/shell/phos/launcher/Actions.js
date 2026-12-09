.pragma library
.import "../bar/Modules.js" as Modules
.import "../desktop/Widgets.js" as Widgets
.import "../theme/Styles.js" as Styles
.import "../theme/Palettes.js" as Palettes

var list = [
    { id: "lock", label: "Lock", icon: "lock", keywords: "lock screen session", run: "Session.lock" },
    { id: "sleep", label: "Sleep", icon: "bedtime", keywords: "suspend standby", run: "Session.sleep" },
    { id: "log-out", label: "Log out", icon: "logout", keywords: "logout sign out exit session", run: "Session.logOut" },
    { id: "restart", label: "Restart", icon: "restart_alt", keywords: "reboot", run: "Session.restart" },
    { id: "shut-down", label: "Shut down", icon: "power_settings_new", keywords: "shutdown power off poweroff halt", run: "Session.shutDown" },
    { id: "night-light", label: "Night light", icon: "nightlight", keywords: "blue light warm sunset", run: "Shell.cycleNightLight", state: "Shell.nightLightLabel" },
    { id: "do-not-disturb", label: "Do not disturb", icon: "do_not_disturb_on", keywords: "dnd silence quiet notifications", run: "Settings.doNotDisturb" },
    { id: "keep-awake", label: "Keep awake", icon: "coffee", keywords: "caffeine idle inhibit stay awake", run: "Shell.keepAwake" },
    { id: "next-preset", label: "Wear the next preset", icon: "styler", keywords: "look theme cycle", run: "Look.cycle", arguments: [1] },
    { id: "screenshot-region", label: "Screenshot of a region", icon: "screenshot_region", keywords: "capture screen shot", run: "Exec.detached", arguments: [["screenshot", "region"]] },
    { id: "screenshot-screen", label: "Screenshot of the screen", icon: "screenshot_monitor", keywords: "capture screen shot", run: "Exec.detached", arguments: [["screenshot", "screen"]] },
    { id: "screenshot-annotate", label: "Annotate a region", icon: "draw", keywords: "screenshot capture annotate satty", run: "Exec.detached", arguments: [["screenshot", "annotate"]] },
    { id: "pick-colour", label: "Pick a colour", icon: "colorize", keywords: "color picker hyprpicker", run: "Exec.detached", arguments: [["hyprpicker", "--autocopy"]] },
    { id: "recognize-text", label: "Copy text from the screen", icon: "document_scanner", keywords: "ocr read recognise recognize capture", run: "Capture.recognizeText" },
    { id: "record-region", label: "Record a region", icon: "screen_record", keywords: "capture video screencast recording", run: "Capture.record", arguments: ["region", "none"] },
    { id: "record-screen", label: "Record the screen with sound", icon: "videocam", keywords: "capture video screencast recording audio", run: "Capture.record", arguments: ["screen", "system"] },
    { id: "record-stop", label: "Stop recording", icon: "stop_circle", keywords: "capture video screencast end", run: "Capture.stop" },
    { id: "displays-reset", label: "Reset displays", icon: "monitor", keywords: "monitor screen arrangement scale resolution default", run: "Displays.reset" },
    { id: "tailnet", label: "Connect or disconnect the tailnet", icon: "hub", keywords: "tailscale vpn up down", run: "Tailscale.toggle", state: "Tailscale.stateLabel" },
    { id: "exit-node-off", label: "Stop using an exit node", icon: "vpn_key_off", keywords: "tailscale exit node none direct", run: "Tailscale.setExitNode", arguments: [null] },
    { id: "taildrop-receive", label: "Receive Taildrop files", icon: "download", keywords: "tailscale files inbox downloads", run: "Tailscale.receiveFiles" },
    { id: "deploy-fetch", label: "Check for a deploy now", icon: "rocket_launch", keywords: "comin fetch update system rebuild", run: "Deploy.fetch" },
    { id: "input-mode", label: "Switch input method", icon: "translate", keywords: "japanese mozc fcitx keyboard ime", run: "InputMode.toggle", state: "InputMode.label" },
    { id: "charge-limit-80", label: "Charge to 80%", icon: "battery_charging_80", keywords: "battery charge limit threshold", run: "Hardware.setChargeLimit", arguments: [80] },
    { id: "charge-limit-100", label: "Charge to full", icon: "battery_charging_full", keywords: "battery charge limit threshold", run: "Hardware.setChargeLimit", arguments: [100] },
    { id: "firmware-update", label: "Update firmware", icon: "system_update_alt", keywords: "fwupd bios", run: "Firmware.install" },
    { id: "burst-muting", label: "Mute notification bursts", icon: "speed", keywords: "notifications spam mute", run: "Settings.notificationBurstMuting" },
    { id: "equalizer", label: "Equalizer", icon: "equalizer", keywords: "audio sound bass treble", run: ["equalizer", "toggle"], state: "Equalizer.enabled" },
    { id: "equalizer-bypass", label: "Bypass the equalizer", icon: "compare", keywords: "audio sound compare flat", run: "Equalizer.bypassed" },
    { id: "note", label: "Add a sticky note", icon: "sticky_note_2", keywords: "notes write memo", run: "Stage.note" },
    { id: "shelf", label: "Shelf", icon: "inventory_2", keywords: "files tray drop park", run: "Shelf.open" },
    { id: "shelf-clear", label: "Clear the shelf", icon: "delete_sweep", keywords: "files tray empty", run: "Shelf.clear" },
    { id: "picture-file", label: "Choose a picture for the frame", icon: "image", keywords: "photo widget frame", run: "Picture.choose", arguments: [false] },
    { id: "picture-folder", label: "Choose a folder for the frame", icon: "photo_library", keywords: "photo widget frame slideshow", run: "Picture.choose", arguments: [true] }
];

var surfaceLabels = {
    settings: "quick settings",
    calendar: "calendar and notifications",
    bento: "bento hub",
    clipboard: "clipboard history",
    wallpapers: "wallpaper picker",
    session: "power menu",
    shortcuts: "keyboard shortcuts",
    keybinds: "keybind editor",
    overview: "workspace overview",
    displays: "displays",
    displayMode: "display mode",
    battery: "battery and laptop",
    privacy: "privacy",
    activity: "running activities",
    timer: "timers",
    tailscale: "Tailscale",
    deploy: "deploy",
    health: "service health",
    screenTime: "screen time"
};
var ownSurfaces = ["launcher", "edit", "overflow"];

var editorTabs = [
    { key: "presets", label: "Edit presets", icon: "bookmarks", keywords: "look preset theme save" },
    {
        key: "style", label: "Edit style and palette", icon: "palette",
        keywords: "style palette colours colors accent blur shape font wallpaper "
            + Styles.list.map(style => style.name).concat(Palettes.list.map(palette => palette.name)).join(" ")
    },
    { key: "bar", label: "Edit bar", icon: "toolbar", keywords: "bar edge zones modules shell top bottom" },
    { key: "widgets", label: "Edit widgets", icon: "widgets", keywords: "widgets desktop place" }
];

function shown(visible, label, place) {
    return { label: (visible ? "Hide " : "Show ") + label + place, icon: visible ? "visibility_off" : "visibility" };
}

var sources = [
    services => services.Session.restartTargets.map(target => ({
        id: "restart-" + target.key, label: target.detail, icon: target.icon,
        keywords: "reboot boot " + target.label, run: "Session.restartInto", arguments: [target.key]
    })),
    services => services.Tailscale.exitNodeOptions.map(device => ({
        id: "exit-node-" + device.name, label: "Use " + device.name + " as the exit node", icon: "vpn_key",
        keywords: "tailscale exit node vpn", run: "Tailscale.setExitNode", arguments: [device]
    })),
    services => services.Tailscale.devices.filter(device => device.address !== "").map(device => ({
        id: "copy-address-" + device.name, label: "Copy the address of " + device.name, icon: "content_copy",
        keywords: "tailscale ip device", run: "Tailscale.copy", arguments: [device.address]
    })),
    services => services.Tailscale.devices.filter(device => device.dnsName !== "").map(device => ({
        id: "copy-name-" + device.name, label: "Copy the name of " + device.name, icon: "content_copy",
        keywords: "tailscale dns magicdns device", run: "Tailscale.copy", arguments: [device.dnsName]
    })),
    services => services.Tailscale.devices.filter(device => device.receivesFiles && device.online).map(device => ({
        id: "send-files-" + device.name, label: "Send files to " + device.name, icon: "upload",
        keywords: "tailscale taildrop share", run: "Tailscale.chooseFiles", arguments: [device]
    })),
    services => services.Health.services.filter(service => service.startable).map(service => ({
        id: "service-" + service.id, label: (service.state === "down" ? "Start " : "Restart ") + service.label, icon: service.icon,
        keywords: "service systemd health", run: service.state === "down" ? "Health.start" : "Health.restart", arguments: [service.id]
    })),
    services => services.Health.services.filter(service => service.launchCommand).map(service => ({
        id: "launch-" + service.id, label: "Open " + service.label, icon: service.icon,
        keywords: "service health", run: "Health.launch", arguments: [service.id]
    })),
    services => services.Displays.modes.map(mode => ({
        id: "display-mode-" + mode.key, label: mode.action, icon: mode.icon,
        keywords: "display monitor screen projector beamer tv present presentation duplicate " + mode.label,
        run: "Displays.choose", arguments: [mode.key]
    })),
    services => services.Equalizer.presets.map(preset => ({
        id: "equalizer-preset-" + preset.name, label: "Equalizer: " + preset.name, icon: "equalizer",
        keywords: "audio sound preset", run: "Equalizer.apply", arguments: [preset.gains]
    })),
    services => services.Shelf.count === 0 ? [] : [{
        id: "shelf-copy", label: "Copy the files on the shelf", icon: "content_copy",
        keywords: "files tray clipboard", run: "Shelf.copy", arguments: [services.Shelf.paths]
    }],
    services => services.Look.presets.map(preset => ({
        id: "preset-" + preset.id, label: "Wear " + preset.name, icon: "styler",
        keywords: "preset look theme style", run: "Look.applyPreset", arguments: [preset.id]
    })),
    services => services.Shell.surfaces.filter(name => ownSurfaces.indexOf(name) < 0).map(name => ({
        id: "open-" + name, label: "Open " + (surfaceLabels[name] || name), icon: "open_in_new",
        keywords: "panel overlay " + name, run: "Surface.toggle", arguments: [name]
    })),
    services => editorTabs.map(tab => ({
        id: "edit-" + tab.key, label: tab.label, icon: tab.icon, keywords: tab.keywords, tag: "Edit", run: "Editor.tab", arguments: [tab.key]
    })),
    services => Modules.list.map(module => ({
        id: "edit-module-" + module.id, label: "Edit " + module.label + " in the bar", icon: module.icon,
        keywords: "module bar " + module.id, tag: "Edit", run: "Editor.module", arguments: [module.id]
    })),
    services => Widgets.list.map(widget => ({
        id: "edit-widget-" + widget.id, label: "Edit " + widget.label + " widget", icon: widget.icon,
        keywords: "widget desktop " + widget.id, tag: "Edit", run: "Editor.widget", arguments: [widget.id]
    })),
    services => Modules.list.map(module => {
        const visible = services.Look.hasModule(module.id);
        return Object.assign(shown(visible, module.label, " in the bar"), {
            id: "toggle-module-" + module.id, keywords: "module bar toggle " + module.id,
            run: visible ? "Look.hideModule" : "Look.showModule", arguments: visible ? [module.id] : [module.id, "end"]
        });
    }),
    services => Widgets.list.map(widget => {
        const visible = Boolean((services.Look.widgets[widget.id] || {}).visible);
        return Object.assign(shown(visible, widget.label, " widget"), {
            id: "toggle-widget-" + widget.id, keywords: "widget desktop toggle " + widget.id,
            run: "Look.setWidgetVisible", arguments: [widget.id, !visible]
        });
    })
];

function all(services) {
    return sources.reduce((found, source) => found.concat(source(services)), list);
}
