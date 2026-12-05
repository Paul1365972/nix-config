import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.services

Scope {
    id: root

    function hex(c: color): string {
        return c.toString().slice(1, 7);
    }

    function applyHyprland(): void {
        const lua = `hl.config({ general = { col = { active_border = "rgb(${hex(Theme.accent)})", inactive_border = "rgba(${hex(Theme.outline)}aa)" } }, misc = { background_color = "rgb(${hex(Theme.background)})" } })`;
        Quickshell.execDetached(["hyprctl", "eval", lua]);
    }

    function apply(): void {
        applyHyprland();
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
            `tab_bar_background ${Theme.background}`,
            ...Theme.scheme.terminal.map((color, index) => `color${index} ${color}`)
        ];
        kitty.setText(lines.join("\n") + "\n");
        Quickshell.execDetached(["dconf", "write", "/org/gnome/desktop/interface/color-scheme", Theme.dark ? "'prefer-dark'" : "'prefer-light'"]);
        Quickshell.execDetached(["dconf", "write", "/org/gnome/desktop/interface/gtk-theme", Theme.dark ? "'adw-gtk3-dark'" : "'adw-gtk3'"]);
    }

    Component.onCompleted: Qt.callLater(apply)

    Connections {
        target: Theme
        function onSchemeChanged(): void { Qt.callLater(root.apply); }
        function onAccentChanged(): void { Qt.callLater(root.apply); }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "configreloaded")
                root.applyHyprland();
        }
    }

    FileView {
        id: kitty
        path: `${Quickshell.env("HOME")}/.config/kitty/phos-theme.conf`
        preload: false
        printErrors: false
        atomicWrites: true
        onSaved: Quickshell.execDetached(["pkill", "-USR1", "-x", "kitty"])
    }

    IpcHandler {
        target: "theme"
        function set(key: string): void { Settings.theme = key; }
        function next(): void { Theme.cycle(1); }
    }
}
