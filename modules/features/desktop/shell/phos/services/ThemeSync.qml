pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.theme

Singleton {
    id: root

    readonly property string signature: `${Theme.scheme.key}${Theme.accent}`

    function hex(color: color): string {
        return color.toString().slice(1, 7);
    }

    function hyprlandLua(): string {
        return `hl.config({ general = { col = { active_border = "rgb(${hex(Theme.accent)})", inactive_border = "rgba(${hex(Theme.outline)}aa)" } }, misc = { background_color = "rgb(${hex(Theme.background)})" } })`;
    }

    function kittyConfig(): string {
        const scheme = Theme.scheme;
        const lines = [
            `foreground ${Theme.text}`,
            `background ${Theme.background}`,
            `selection_foreground ${Theme.onAccent}`,
            `selection_background ${Theme.accent}`,
            `cursor ${Theme.accent}`,
            `cursor_text_color ${Theme.background}`,
            `url_color ${Theme.secondary}`,
            `active_border_color ${Theme.accent}`,
            `inactive_border_color ${Theme.outline}`,
            `active_tab_foreground ${Theme.onAccent}`,
            `active_tab_background ${Theme.accent}`,
            `inactive_tab_foreground ${Theme.textMuted}`,
            `inactive_tab_background ${Theme.surface}`,
            `tab_bar_background ${Theme.background}`
        ];
        for (let index = 0; index < scheme.terminal.length; index++)
            lines.push(`color${index} ${scheme.terminal[index]}`);
        return lines.join("\n") + "\n";
    }

    function applyHyprland(): void {
        hyprland.command = ["hyprctl", "eval", hyprlandLua()];
        hyprland.running = true;
    }

    function apply(): void {
        applyHyprland();
        kitty.setText(kittyConfig());
        colorScheme.command = ["dconf", "write", "/org/gnome/desktop/interface/color-scheme", Theme.dark ? "'prefer-dark'" : "'prefer-light'"];
        colorScheme.running = true;
        gtkTheme.command = ["dconf", "write", "/org/gnome/desktop/interface/gtk-theme", Theme.dark ? "'adw-gtk3-dark'" : "'adw-gtk3'"];
        gtkTheme.running = true;
    }

    onSignatureChanged: debounce.restart()
    Component.onCompleted: debounce.restart()

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "configreloaded")
                root.applyHyprland();
        }
    }

    Timer {
        id: debounce

        interval: 150
        onTriggered: root.apply()
    }

    Process {
        id: hyprland
    }

    Process {
        id: colorScheme
    }

    Process {
        id: gtkTheme
    }

    Process {
        id: kittyReload

        command: ["pkill", "-USR1", "-x", "kitty"]
    }

    FileView {
        id: kitty

        path: `${Quickshell.env("HOME")}/.config/kitty/phos-theme.conf`
        atomicWrites: true
        onSaved: kittyReload.running = true
    }
}
