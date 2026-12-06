import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.services
import qs.theme

Scope {
    id: root

    readonly property string greeterWallpaper: Wallpapers.lockPath || Wallpapers.path
    readonly property string greeterLook: JSON.stringify({
        current: {
            style: Look.styleKey,
            palette: Look.paletteKey,
            accentFromWallpaper: Look.accentFromWallpaper,
            wallpaper: greeterWallpaper !== "" ? "/var/lib/phos-greeter/wallpaper" : ""
        },
        presets: []
    })

    function hex(colorValue: color): string {
        return colorValue.toString().slice(1, 7);
    }

    function applyHyprland(suppressAnimations: bool): void {
        const look = Theme.look;
        const lively = !Shell.powerSaving;
        const animate = !suppressAnimations && look.motion !== "none" && lively;
        const windows = look.motion === "spring" ? `spring = "bouncy"` : `bezier = "standard"`;
        const shadowSharp = look.hardShadow > 0 ? "true" : "false";
        const shadowRange = look.hardShadow > 0 ? 1 : 18;
        const shadowPower = look.hardShadow > 0 ? 1 : 3;
        const shadowOffset = look.hardShadow > 0 ? `{ ${look.hardShadow}, ${look.hardShadow} }` : "{ 0, 4 }";
        const shadowColor = look.hardShadow > 0 ? `"rgb(${hex(Theme.shadowColor)})"` : `"rgba(00000055)"`;
        Quickshell.execDetached(["hyprctl", "eval", `
            hl.config({
              general = {
                gaps_in = ${look.gapsIn}, gaps_out = ${look.gapsOut}, border_size = ${look.borderSize},
                col = { active_border = "rgb(${hex(Theme.accent)})", inactive_border = "rgba(${hex(Theme.outline)}aa)" },
              },
              decoration = {
                rounding = ${look.rounding},
                blur = { enabled = ${look.blur && lively} },
                shadow = { enabled = ${look.shadow && lively}, sharp = ${shadowSharp}, range = ${shadowRange}, render_power = ${shadowPower}, offset = ${shadowOffset}, color = ${shadowColor} },
              },
              animations = { enabled = ${animate} },
              misc = { background_color = "rgb(${hex(Theme.background)})" },
            })
            hl.animation({ leaf = "windowsIn", enabled = true, speed = ${look.motion === "snap" ? 2 : 4}, ${windows}, style = "popin 90%" })
            hl.animation({ leaf = "windowsMove", enabled = true, speed = ${look.motion === "snap" ? 2 : 4}, ${windows} })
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
        Quickshell.execDetached(["sh", "-c",
            `dir=/var/lib/phos-greeter; [ -d "$dir" ] || exit 0; ` +
            `if [ -n "$1" ] && [ -r "$1" ]; then cp -Lf "$1" "$dir/wallpaper.tmp" && chmod 0644 "$dir/wallpaper.tmp" && mv -f "$dir/wallpaper.tmp" "$dir/wallpaper"; else rm -f "$dir/wallpaper"; fi; ` +
            `printf '%s\n' "$2" >"$dir/look.json.tmp" && chmod 0644 "$dir/look.json.tmp" && mv -f "$dir/look.json.tmp" "$dir/look.json"`,
            "sh", greeterWallpaper, greeterLook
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
            ...Theme.look.terminal.map((color, index) => `color${index} ${color}`)
        ];
        kitty.setText(lines.join("\n") + "\n");
        applyGtk();
        if (suppressAnimations)
            restoreAnimTimer.restart();
    }

    function refresh(): void {
        apply(Theme.switching);
    }

    Timer {
        id: restoreAnimTimer
        interval: 170
        onTriggered: root.applyHyprland(false)
    }

    Component.onCompleted: Qt.callLater(() => {
        apply(false);
        syncGreeter();
    })
    onGreeterLookChanged: Qt.callLater(syncGreeter)
    onGreeterWallpaperChanged: Qt.callLater(syncGreeter)

    Connections {
        target: Theme
        function onCommitRequested(): void {
            Quickshell.execDetached(["hyprctl", "eval", "hl.config({ animations = { enabled = false } })"]);
        }
        function onAccentChanged(): void { Qt.callLater(root.refresh); }
    }

    Connections {
        target: Look
        function onStyleKeyChanged(): void { Qt.callLater(root.refresh); }
        function onPaletteKeyChanged(): void { Qt.callLater(root.refresh); }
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
}
