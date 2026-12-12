import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.services
import qs.theme

Scope {
    id: root

    readonly property int fetchCardDensity: 2
    property bool light
    property bool animations
    property string interfaceFont
    property string greeterWallpaper
    property string greeterLook
    property string fetchCard
    property string hyprlandScript
    property string terminalTheme
    property string gtkColors

    readonly property var pending: Look.editing ? null : ({
        light: Theme.light,
        animations: !Theme.reducedMotion,
        interfaceFont: Theme.fontFamily + " 11",
        greeterWallpaper: Wallpapers.lockPath || Wallpapers.path,
        greeterLook: JSON.stringify({
            current: {
                style: Look.styleKey,
                palette: Look.paletteKey,
                accentFromWallpaper: Look.accentFromWallpaper,
                wallpaper: (Wallpapers.lockPath || Wallpapers.path) !== "" ? "/var/lib/phos-greeter/wallpaper" : ""
            },
            reduceMotion: Look.reduceMotion,
            presets: []
        }),
        fetchCard: JSON.stringify({
            wallpaper: Wallpapers.path,
            skew: Math.abs(Math.tan(Theme.look.ribbonSkew * Math.PI / 180)),
            border: Theme.borderWidth * root.fetchCardDensity,
            frame: `#${hex(Theme.frame)}`,
            shadow: { x: Theme.shadowDx * root.fetchCardDensity, y: Theme.shadowDy * root.fetchCardDensity, color: `#${hex(Theme.shadowColor)}` },
            stripes: [...new Set([Theme.accent, Theme.secondary, ...Theme.look.backdropColors].map(stripe => `#${hex(stripe)}`))]
        }),
        hyprlandScript: hyprlandConfig(),
        terminalTheme: [
            `foreground ${Theme.text}`,
            `background ${Theme.background}`,
            `selection_foreground ${Theme.accentText}`,
            `selection_background ${Theme.accent}`,
            `cursor ${Theme.accent}`,
            `cursor_text_color ${Theme.accentText}`,
            `cursor_trail ${!Theme.reducedMotion && Theme.spring ? 3 : 0}`,
            `bell_border_color ${Theme.warning}`,
            `url_color ${Theme.secondary}`,
            `active_border_color ${Theme.accent}`,
            `inactive_border_color ${Theme.outline}`,
            `active_tab_foreground ${Theme.accentText}`,
            `active_tab_background ${Theme.accent}`,
            `inactive_tab_foreground ${Theme.textMuted}`,
            `inactive_tab_background ${Theme.surface}`,
            `tab_bar_background ${Theme.background}`,
            ...Theme.look.terminal.map((color, index) => `color${index} ${color}`)
        ].join("\n") + "\n",
        gtkColors: [
            `@define-color accent_color ${Theme.accentInk};`,
            `@define-color accent_bg_color ${Theme.accent};`,
            `@define-color accent_fg_color ${Theme.accentText};`,
            `@define-color theme_selected_bg_color ${Theme.accent};`,
            `@define-color theme_selected_fg_color ${Theme.accentText};`,
            `@define-color window_bg_color ${Theme.background};`,
            `@define-color window_fg_color ${Theme.text};`,
            `@define-color view_bg_color ${Theme.surface};`,
            `@define-color view_fg_color ${Theme.text};`,
            `@define-color headerbar_bg_color ${Theme.surfaceHigh};`,
            `@define-color headerbar_fg_color ${Theme.text};`,
            `@define-color popover_bg_color ${Theme.surface};`,
            `@define-color popover_fg_color ${Theme.text};`
        ].join("\n") + "\n"
    })

    onPendingChanged: {
        if (pending)
            Object.assign(root, pending);
    }

    function hyprlandConfig(): string {
        const look = Theme.look;
        const lively = !Shell.powerSaving;
        const animate = !Theme.reducedMotion;
        const windows = look.motion === "spring" ? `spring = "bouncy"` : `bezier = "standard"`;
        const shadowSharp = look.hardShadow > 0 ? "true" : "false";
        const shadowRange = look.hardShadow > 0 ? 1 : 18;
        const shadowPower = look.hardShadow > 0 ? 1 : 3;
        const shadowOffset = look.hardShadow > 0 ? `{ ${look.shadowDx}, ${look.shadowDy} }` : "{ 0, 4 }";
        const shadowColor = look.hardShadow > 0 ? `"rgb(${hex(Theme.shadowColor)})"` : `"rgba(00000055)"`;
        return `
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
        `;
    }

    function hex(colorValue: color): string {
        return [colorValue.r, colorValue.g, colorValue.b].map(channel => Math.round(channel * 255).toString(16).padStart(2, "0")).join("");
    }

    function writeGtkColors(): void {
        gtk3.setText(gtkColors);
        gtk4.setText(gtkColors);
    }

    onTerminalThemeChanged: kitty.setText(terminalTheme)
    onGtkColorsChanged: writeGtkColors()

    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "configreloaded")
                hyprland.request();
        }
    }

    CoalescingProcess {
        id: hyprland
        command: ["hyprctl", "eval", root.hyprlandScript]
        onCommandChanged: request()
    }

    CoalescingProcess {
        id: desktopInterface
        command: ["sh", "-c",
            `dconf write /org/gnome/desktop/interface/color-scheme "'$1'" && ` +
            `dconf write /org/gnome/desktop/interface/gtk-theme "'$2'" && ` +
            `dconf write /org/gnome/desktop/interface/icon-theme "'$3'" && ` +
            `dconf write /org/gnome/desktop/interface/font-name "'$4'" && ` +
            `dconf write /org/gnome/desktop/interface/enable-animations "$5"`,
            "sh",
            root.light ? "prefer-light" : "prefer-dark",
            root.light ? "adw-gtk3" : "adw-gtk3-dark",
            root.light ? "Papirus" : "Papirus-Dark",
            root.interfaceFont, root.animations ? "true" : "false"
        ]
        onCommandChanged: request()
    }

    CoalescingProcess {
        id: fetchCardPainter
        command: ["phos-fetch-card", root.fetchCard]
        onCommandChanged: request()
    }

    CoalescingProcess {
        id: greeter
        command: ["sh", "-c",
            `dir=/var/lib/phos-greeter; [ -d "$dir" ] || exit 0; ` +
            `if [ -n "$1" ] && [ -r "$1" ]; then cp -Lf "$1" "$dir/wallpaper.tmp" && chmod 0644 "$dir/wallpaper.tmp" && mv -f "$dir/wallpaper.tmp" "$dir/wallpaper"; else rm -f "$dir/wallpaper"; fi; ` +
            `printf '%s\n' "$2" >"$dir/look.json.tmp" && chmod 0644 "$dir/look.json.tmp" && mv -f "$dir/look.json.tmp" "$dir/look.json"`,
            "sh", root.greeterWallpaper, root.greeterLook
        ]
        onCommandChanged: request()
    }

    CoalescingProcess {
        id: kittyReload
        command: ["pkill", "-USR1", "-x", "kitty"]
    }

    FileView {
        id: kitty
        path: `${Quickshell.env("HOME")}/.config/kitty/phos-theme.conf`
        preload: false
        printErrors: false
        atomicWrites: true
        onSaved: kittyReload.request()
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
