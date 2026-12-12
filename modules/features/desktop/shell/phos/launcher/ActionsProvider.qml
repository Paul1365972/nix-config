pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services
import "Match.js" as Match
import "../bar/Modules.js" as Modules
import "../desktop/Widgets.js" as Widgets
import "../theme/Styles.js" as Styles
import "../theme/Palettes.js" as Palettes

LauncherProvider {
    readonly property bool searching: asked && term !== ""
    readonly property var surfaceLabels: ({
        settings: "quick settings",
        calendar: "calendar and notifications",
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
    })
    readonly property var ownSurfaces: ["launcher", "edit", "overflow"]

    readonly property var editorTabs: [
        { key: "presets", label: "Edit presets", icon: "bookmarks", keywords: "look preset theme save" },
        {
            key: "style", label: "Edit style and palette", icon: "palette",
            keywords: "style palette colours colors accent blur shape font wallpaper "
                + Styles.list.map(style => style.name).concat(Palettes.list.map(palette => palette.name)).join(" ")
        },
        { key: "bar", label: "Edit bar", icon: "toolbar", keywords: "bar edge zones modules shell top bottom" },
        { key: "widgets", label: "Edit widgets", icon: "widgets", keywords: "widgets desktop place" }
    ]

    readonly property var catalogue: !searching ? [] : [
        { label: "Lock", icon: "lock", keywords: "lock screen session", run: () => Session.lock() },
        { label: "Sleep", icon: "bedtime", keywords: "suspend standby", run: () => Session.sleep() },
        { label: "Log out", icon: "logout", keywords: "logout sign out exit session", run: () => Session.logOut() },
        { label: "Restart", icon: "restart_alt", keywords: "reboot", run: () => Session.restart() },
        { label: "Shut down", icon: "power_settings_new", keywords: "shutdown power off poweroff halt", run: () => Session.shutDown() },
        { label: "Night light", icon: "nightlight", keywords: "blue light warm sunset", run: () => Shell.cycleNightLight(), detail: Shell.nightLightLabel },
        { label: "Do not disturb", icon: "do_not_disturb_on", keywords: "dnd silence quiet notifications", run: () => Settings.doNotDisturb = !Settings.doNotDisturb, detail: Settings.doNotDisturb ? "On" : "Off" },
        { label: "Keep awake", icon: "coffee", keywords: "caffeine idle inhibit stay awake", run: () => Shell.keepAwake = !Shell.keepAwake, detail: Shell.keepAwake ? "On" : "Off" },
        { label: "Wear the next preset", icon: "styler", keywords: "look theme cycle", run: () => Look.cycle(1) },
        { label: "Screenshot of a region", icon: "screenshot_region", keywords: "capture screen shot", run: () => Quickshell.execDetached(["screenshot", "region"]) },
        { label: "Screenshot of the screen", icon: "screenshot_monitor", keywords: "capture screen shot", run: () => Quickshell.execDetached(["screenshot", "screen"]) },
        { label: "Annotate a region", icon: "draw", keywords: "screenshot capture annotate satty", run: () => Quickshell.execDetached(["screenshot", "annotate"]) },
        { label: "Pick a colour", icon: "colorize", keywords: "color picker hyprpicker", run: () => Quickshell.execDetached(["hyprpicker", "--autocopy"]) },
        { label: "Copy text from the screen", icon: "document_scanner", keywords: "ocr read recognise recognize capture", run: () => Capture.recognizeText() },
        { label: "Record a region", icon: "screen_record", keywords: "capture video screencast recording", run: () => Capture.record("region", "none") },
        { label: "Record the screen with sound", icon: "videocam", keywords: "capture video screencast recording audio", run: () => Capture.record("screen", "system") },
        { label: "Stop recording", icon: "stop_circle", keywords: "capture video screencast end", run: () => Capture.stop() },
        { label: "Reset displays", icon: "monitor", keywords: "monitor screen arrangement scale resolution default", run: () => Displays.reset() },
        { label: "Connect or disconnect the tailnet", icon: "hub", keywords: "tailscale vpn up down", run: () => Tailscale.toggle(), detail: Tailscale.stateLabel },
        { label: "Stop using an exit node", icon: "vpn_key_off", keywords: "tailscale exit node none direct", run: () => Tailscale.setExitNode(null) },
        { label: "Receive Taildrop files", icon: "download", keywords: "tailscale files inbox downloads", run: () => Tailscale.receiveFiles() },
        { label: "Check for a deploy now", icon: "rocket_launch", keywords: "comin fetch update system rebuild", run: () => Deploy.fetch() },
        { label: "Switch input method", icon: "translate", keywords: "japanese mozc fcitx keyboard ime", run: () => InputMode.toggle(), detail: InputMode.label },
        { label: "Charge to 80%", icon: "battery_charging_80", keywords: "battery charge limit threshold", run: () => Hardware.setChargeLimit(80) },
        { label: "Charge to full", icon: "battery_charging_full", keywords: "battery charge limit threshold", run: () => Hardware.setChargeLimit(100) },
        { label: "Update firmware", icon: "system_update_alt", keywords: "fwupd bios", run: () => Firmware.install() },
        { label: "Mute notification bursts", icon: "speed", keywords: "notifications spam mute", run: () => Settings.notificationBurstMuting = !Settings.notificationBurstMuting, detail: Settings.notificationBurstMuting ? "On" : "Off" },
        { label: "Equalizer", icon: "equalizer", keywords: "audio sound bass treble", run: () => Equalizer.setEnabled(!Equalizer.enabled), detail: Equalizer.enabled ? "On" : "Off" },
        { label: "Bypass the equalizer", icon: "compare", keywords: "audio sound compare flat", run: () => Equalizer.bypassed = !Equalizer.bypassed, detail: Equalizer.bypassed ? "On" : "Off" },
        { label: "Add a sticky note", icon: "sticky_note_2", keywords: "notes write memo", run: () => { Look.setWidgetVisible("notes", true); Notes.add(""); } },
        { label: "Shelf", icon: "inventory_2", keywords: "files tray drop park", run: () => Shelf.open = !Shelf.open, detail: Shelf.open ? "On" : "Off" },
        { label: "Clear the shelf", icon: "delete_sweep", keywords: "files tray empty", run: () => Shelf.clear() },
        { label: "Choose a picture for the frame", icon: "image", keywords: "photo widget frame", run: () => Picture.choose(false) },
        { label: "Choose a folder for the frame", icon: "photo_library", keywords: "photo widget frame slideshow", run: () => Picture.choose(true) },
        ...Session.restartTargets.map(target => ({
            label: target.detail, icon: target.icon,
            keywords: "reboot boot " + target.label, run: () => Session.restartInto(target.key)
        })),
        ...Tailscale.exitNodeOptions.map(device => ({
            label: "Use " + device.name + " as the exit node", icon: "vpn_key",
            keywords: "tailscale exit node vpn", run: () => Tailscale.setExitNode(device)
        })),
        ...Tailscale.devices.filter(device => device.address !== "").map(device => ({
            label: "Copy the address of " + device.name, icon: "content_copy",
            keywords: "tailscale ip device", run: () => Tailscale.copy(device.address)
        })),
        ...Tailscale.devices.filter(device => device.dnsName !== "").map(device => ({
            label: "Copy the name of " + device.name, icon: "content_copy",
            keywords: "tailscale dns magicdns device", run: () => Tailscale.copy(device.dnsName)
        })),
        ...Tailscale.devices.filter(device => device.receivesFiles && device.online).map(device => ({
            label: "Send files to " + device.name, icon: "upload",
            keywords: "tailscale taildrop share", run: () => Tailscale.chooseFiles(device)
        })),
        ...Health.services.filter(service => service.startable).map(service => ({
            label: (service.state === "down" ? "Start " : "Restart ") + service.label, icon: service.icon,
            keywords: "service systemd health", run: () => service.state === "down" ? Health.start(service.id) : Health.restart(service.id)
        })),
        ...Health.services.filter(service => service.launchCommand).map(service => ({
            label: "Open " + service.label, icon: service.icon,
            keywords: "service health", run: () => Health.launch(service.id)
        })),
        ...Displays.modes.map(mode => ({
            label: mode.action, icon: mode.icon,
            keywords: "display monitor screen projector beamer tv present presentation duplicate " + mode.label,
            run: () => Displays.choose(mode.key)
        })),
        ...Equalizer.presets.map(preset => ({
            label: "Equalizer: " + preset.name, icon: "equalizer",
            keywords: "audio sound preset", run: () => Equalizer.apply(preset.gains)
        })),
        ...(Shelf.count === 0 ? [] : [{
            label: "Copy the files on the shelf", icon: "content_copy",
            keywords: "files tray clipboard", run: () => Shelf.copy(Shelf.paths)
        }]),
        ...Look.presets.map(preset => ({
            label: "Wear " + preset.name, icon: "styler",
            keywords: "preset look theme style", run: () => Look.applyPreset(preset.id)
        })),
        ...Shell.surfaces.filter(name => ownSurfaces.indexOf(name) < 0).map(name => ({
            label: "Open " + (surfaceLabels[name] || name), icon: "open_in_new",
            keywords: "panel overlay " + name, run: () => Shell.toggle(name, Shell.focusedScreen)
        })),
        ...editorTabs.map(tab => ({
            label: tab.label, icon: tab.icon, keywords: tab.keywords, tag: "Edit", run: () => Shell.openEdit(Shell.focusedScreen, tab.key)
        })),
        ...Modules.list.map(module => ({
            label: "Edit " + module.label + " in the bar", icon: module.icon,
            keywords: "module bar " + module.id, tag: "Edit", run: () => { Shell.openEdit(Shell.focusedScreen, "bar"); Edit.selectModule(module.id); }
        })),
        ...Widgets.list.map(widget => ({
            label: "Edit " + widget.label + " widget", icon: widget.icon,
            keywords: "widget desktop " + widget.id, tag: "Edit", run: () => { Shell.openEdit(Shell.focusedScreen, "widgets"); Edit.selectWidget(widget.id); }
        })),
        ...Modules.list.map(module => {
            const visible = Look.hasModule(module.id);
            return Object.assign(shown(visible, module.label, " in the bar"), {
                keywords: "module bar toggle " + module.id,
                run: () => visible ? Look.hideModule(module.id) : Look.showModule(module.id, "end")
            });
        }),
        ...Widgets.list.map(widget => {
            const visible = Boolean((Look.widgets[widget.id] || {}).visible);
            return Object.assign(shown(visible, widget.label, " widget"), {
                keywords: "widget desktop toggle " + widget.id,
                run: () => Look.setWidgetVisible(widget.id, !visible)
            });
        })
    ]

    onSearchingChanged: {
        Tailscale.readers += searching ? 1 : -1;
        Health.readers += searching ? 1 : -1;
    }
    Component.onDestruction: {
        Tailscale.readers -= searching ? 1 : 0;
        Health.readers -= searching ? 1 : 0;
    }

    results: term === "" ? [] : catalogue
        .map(action => ({ action: action, rank: Match.score(term, action.label, action.keywords) }))
        .filter(candidate => candidate.rank > 0)
        .sort((left, right) => right.rank - left.rank)
        .slice(0, 12)
        .map(candidate => ({
            title: candidate.action.label,
            detail: candidate.action.detail ?? "",
            icon: candidate.action.icon,
            tag: candidate.action.tag ?? "Action",
            run: candidate.action.run,
            rank: candidate.rank
        }))

    function shown(visible: bool, label: string, place: string): var {
        return { label: (visible ? "Hide " : "Show ") + label + place, icon: visible ? "visibility_off" : "visibility" };
    }

    function activate(result: var, alternate: bool): void {
        result.run();
    }
}
