import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.services
import qs.theme

Scope {
    id: root

    function hex(colorValue: color): string {
        return colorValue.toString().slice(1, 7);
    }

    function applyHyprland(suppressAnimations: bool): void {
        const rice = Theme.rice;
        const lively = !Shell.powerSaving;
        const animate = !suppressAnimations && rice.motion !== "none" && lively;
        const windows = rice.motion === "spring" ? `spring = "bouncy"` : `bezier = "standard"`;
        const shadowSharp = rice.hardShadow > 0 ? "true" : "false";
        const shadowRange = rice.hardShadow > 0 ? 1 : 18;
        const shadowPower = rice.hardShadow > 0 ? 1 : 3;
        const shadowOffset = rice.hardShadow > 0 ? `{ ${rice.hardShadow}, ${rice.hardShadow} }` : "{ 0, 4 }";
        const shadowColor = rice.hardShadow > 0 ? `"rgb(${hex(Theme.shadowColor)})"` : `"rgba(00000055)"`;
        Quickshell.execDetached(["hyprctl", "eval", `
            hl.config({
              general = {
                gaps_in = ${rice.gapsIn}, gaps_out = ${rice.gapsOut}, border_size = ${rice.borderSize},
                col = { active_border = "rgb(${hex(Theme.accent)})", inactive_border = "rgba(${hex(Theme.outline)}aa)" },
              },
              decoration = {
                rounding = ${rice.rounding},
                blur = { enabled = ${rice.blur && lively} },
                shadow = { enabled = ${rice.shadow && lively}, sharp = ${shadowSharp}, range = ${shadowRange}, render_power = ${shadowPower}, offset = ${shadowOffset}, color = ${shadowColor} },
              },
              animations = { enabled = ${animate} },
              misc = { background_color = "rgb(${hex(Theme.background)})" },
            })
            hl.animation({ leaf = "windowsIn", enabled = true, speed = ${rice.motion === "snap" ? 2 : 4}, ${windows}, style = "popin 90%" })
            hl.animation({ leaf = "windowsMove", enabled = true, speed = ${rice.motion === "snap" ? 2 : 4}, ${windows} })
        `]);
    }

    function applyGtk(): void {
        const colors = {
            accent_color: Theme.accent, accent_bg_color: Theme.accent, accent_fg_color: Theme.accentText,
            window_bg_color: Theme.background, window_fg_color: Theme.text,
            view_bg_color: Theme.surface, view_fg_color: Theme.text,
            headerbar_bg_color: Theme.background, headerbar_fg_color: Theme.text, headerbar_backdrop_color: Theme.background,
            sidebar_bg_color: Theme.background, sidebar_fg_color: Theme.text, sidebar_backdrop_color: Theme.background,
            card_bg_color: Theme.surface, card_fg_color: Theme.text,
            popover_bg_color: Theme.surfaceHigh, popover_fg_color: Theme.text,
            dialog_bg_color: Theme.surface, dialog_fg_color: Theme.text
        };
        const css = Object.entries(colors).map(([name, value]) => `@define-color ${name} ${value};`).join("\n") + "\n";
        gtk3.setText(css);
        gtk4.setText(css);
        const scheme = Theme.light ? "prefer-light" : "prefer-dark";
        const gtkTheme = Theme.light ? "adw-gtk3" : "adw-gtk3-dark";
        Quickshell.execDetached(["sh", "-c", `gsettings set org.gnome.desktop.interface color-scheme '${scheme}' 2>/dev/null; gsettings set org.gnome.desktop.interface gtk-theme '${gtkTheme}' 2>/dev/null`]);
    }

    function syncGreeter(): void {
        const wallPath = Wallpapers.lockPath || Wallpapers.path;
        const greeterWall = wallPath !== "" ? "/var/lib/phos-greeter/wallpaper" : "";
        const payload = JSON.stringify({
            rice: Settings.rice,
            sekaiGroup: Settings.sekaiGroup,
            sekaiDark: Settings.sekaiDark,
            accentFromWallpaper: Settings.accentFromWallpaper,
            tsukiParchment: Settings.tsukiParchment,
            wallpapers: greeterWall !== "" ? { [Settings.rice]: greeterWall } : {},
            lockWallpapers: greeterWall !== "" ? { [Settings.rice]: greeterWall } : {}
        });
        Quickshell.execDetached(["sh", "-c",
            `dir=/var/lib/phos-greeter; [ -d "$dir" ] || exit 0; ` +
            `if [ -n "$1" ] && [ -r "$1" ]; then cp -Lf "$1" "$dir/wallpaper.tmp" && chmod 0644 "$dir/wallpaper.tmp" && mv -f "$dir/wallpaper.tmp" "$dir/wallpaper"; else rm -f "$dir/wallpaper"; fi; ` +
            `printf '%s\n' "$2" > "$dir/settings.json.tmp" && chmod 0644 "$dir/settings.json.tmp" && mv -f "$dir/settings.json.tmp" "$dir/settings.json"`,
            "sh", wallPath, payload
        ]);
    }

    function apply(suppressAnimations: bool): void {
        applyHyprland(suppressAnimations);
        const lines = [
            `foreground ${Theme.text}`,
            `background ${Theme.background}`,
            `selection_foreground ${Theme.accentText}`,
            `selection_background ${Theme.accent}`,
            `cursor ${Theme.accent}`,
            `cursor_text_color ${Theme.background}`,
            `url_color ${Theme.secondary}`,
            `active_border_color ${Theme.accent}`,
            `inactive_border_color ${Theme.outline}`,
            `active_tab_foreground ${Theme.accentText}`,
            `active_tab_background ${Theme.accent}`,
            `inactive_tab_foreground ${Theme.textMuted}`,
            `inactive_tab_background ${Theme.surface}`,
            `tab_bar_background ${Theme.background}`,
            ...Theme.rice.terminal.map((color, index) => `color${index} ${color}`)
        ];
        kitty.setText(lines.join("\n") + "\n");
        applyGtk();
        syncGreeter();
        if (suppressAnimations)
            restoreAnimTimer.restart();
    }

    Timer {
        id: restoreAnimTimer
        interval: 170
        onTriggered: root.applyHyprland(false)
    }

    Component.onCompleted: Qt.callLater(() => apply(false))

    Connections {
        target: Theme
        function onCommitRequested(key: string): void {
            Quickshell.execDetached(["hyprctl", "eval", "hl.config({ animations = { enabled = false } })"]);
        }
        function onRiceChanged(): void { Qt.callLater(() => root.apply(Theme.switching)); }
        function onAccentChanged(): void { Qt.callLater(() => root.apply(false)); }
    }

    Connections {
        target: Wallpapers
        function onPathChanged(): void { Qt.callLater(root.syncGreeter); }
        function onLockPathChanged(): void { Qt.callLater(root.syncGreeter); }
    }

    Connections {
        target: Shell
        function onPowerSavingChanged(): void { root.applyHyprland(false); }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "configreloaded")
                root.applyHyprland(false);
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

    FileView {
        id: gtk3
        path: `${Quickshell.env("HOME")}/.config/gtk-3.0/phos-colors.css`
        preload: false
        printErrors: false
        atomicWrites: true
    }

    FileView {
        id: gtk4
        path: `${Quickshell.env("HOME")}/.config/gtk-4.0/phos-colors.css`
        preload: false
        printErrors: false
        atomicWrites: true
    }

    IpcHandler {
        target: "rice"
        function set(key: string): void { Theme.switchTo(key); }
        function next(): void { Theme.cycle(1); }
    }
}
