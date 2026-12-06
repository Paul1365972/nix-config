pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var widgetCatalog: [
        { id: "weather", label: "Weather", icon: "partly_cloudy_day", width: 300, height: 248 },
        { id: "calendar", label: "Calendar", icon: "calendar_month", width: 300, height: 226 },
        { id: "palette", label: "Palette", icon: "palette", width: 300, height: 158 },
        { id: "user", label: "Profile & Stats", icon: "person", width: 320, height: 164 },
        { id: "clock", label: "Flip Clock", icon: "schedule", width: 320, height: 184 },
        { id: "todo", label: "To-Do List", icon: "checklist", width: 320, height: 246 },
        { id: "plainClock", label: "Classic Clock", icon: "access_time", width: 340, height: 186 }
    ]

    readonly property var presets: store.presets ?? []

    function defaultLayout(riceKey: string): var {
        const isSekai = riceKey === "sekaipop";
        const isHigan = riceKey === "higan";
        const isTsuki = riceKey === "tsuki";
        return {
            weather: { x: 28, y: 68, width: 300, height: 248, visible: isSekai, locked: false },
            calendar: { x: 28, y: 332, width: 300, height: 226, visible: isSekai, locked: false },
            palette: { x: 28, y: 574, width: 300, height: 158, visible: isSekai, locked: false },
            user: { x: 1252, y: 68, width: 320, height: 164, visible: isSekai, locked: false },
            clock: { x: 1252, y: 248, width: 320, height: 184, visible: isSekai, locked: false },
            todo: { x: 1252, y: 448, width: 320, height: 246, visible: isSekai, locked: false },
            plainClock: { x: 44, y: 740, width: 340, height: 186, visible: isHigan || isTsuki, locked: false }
        };
    }

    function widgetsFor(riceKey: string): var {
        const base = defaultLayout(riceKey);
        const saved = (store.layouts ?? {})[riceKey] ?? {};
        const merged = {};
        for (const item of widgetCatalog) {
            const def = base[item.id];
            const ov = saved[item.id] ?? {};
            merged[item.id] = {
                x: ov.x !== undefined ? Math.round(ov.x) : def.x,
                y: ov.y !== undefined ? Math.round(ov.y) : def.y,
                width: ov.width !== undefined ? Math.round(ov.width) : def.width,
                height: ov.height !== undefined ? Math.round(ov.height) : def.height,
                visible: ov.visible !== undefined ? Boolean(ov.visible) : def.visible,
                locked: ov.locked !== undefined ? Boolean(ov.locked) : def.locked
            };
        }
        return merged;
    }

    function rectFor(riceKey: string, id: string): var {
        return widgetsFor(riceKey)[id] ?? { x: 40, y: 80, width: 300, height: 180, visible: false, locked: false };
    }

    function updateWidget(riceKey: string, id: string, patch: var): void {
        const layouts = Object.assign({}, store.layouts ?? {});
        const riceMap = Object.assign({}, widgetsFor(riceKey));
        riceMap[id] = Object.assign({}, riceMap[id], patch);
        layouts[riceKey] = riceMap;
        store.layouts = layouts;
    }

    function setWidgetPos(riceKey: string, id: string, x: real, y: real): void {
        updateWidget(riceKey, id, { x: Math.round(x), y: Math.round(y) });
    }

    function setWidgetVisible(riceKey: string, id: string, visible: bool): void {
        updateWidget(riceKey, id, { visible: visible });
    }

    function setWidgetLocked(riceKey: string, id: string, locked: bool): void {
        updateWidget(riceKey, id, { locked: locked });
    }

    function allLocked(riceKey: string): bool {
        const map = widgetsFor(riceKey);
        let visibleCount = 0;
        for (const item of widgetCatalog) {
            if (map[item.id].visible) {
                visibleCount++;
                if (!map[item.id].locked)
                    return false;
            }
        }
        return visibleCount > 0;
    }

    function setAllLocked(riceKey: string, locked: bool): void {
        const layouts = Object.assign({}, store.layouts ?? {});
        const riceMap = widgetsFor(riceKey);
        const next = {};
        for (const item of widgetCatalog)
            next[item.id] = Object.assign({}, riceMap[item.id], { locked: locked });
        layouts[riceKey] = next;
        store.layouts = layouts;
    }

    function resetRice(riceKey: string): void {
        const layouts = Object.assign({}, store.layouts ?? {});
        layouts[riceKey] = defaultLayout(riceKey);
        store.layouts = layouts;
    }

    function snapshotCurrent(name: string, id: string): var {
        const key = Settings.rice;
        return {
            id: id,
            name: name.trim() || `${key} preset`,
            rice: key,
            group: Settings.sekaiGroup,
            dark: Settings.sekaiDark,
            wallpaper: Settings.wallpapers[key] ?? "",
            lockWallpaper: Settings.lockWallpapers[key] ?? "",
            barEdge: Settings.barEdge,
            widgets: widgetsFor(key)
        };
    }

    function savePreset(name: string): void {
        const list = (store.presets ?? []).slice(0, 11);
        const id = `p-${Date.now()}`;
        list.unshift(snapshotCurrent(name, id));
        store.presets = list;
    }

    function overwritePreset(id: string): void {
        const list = (store.presets ?? []).slice();
        const idx = list.findIndex(entry => entry.id === id);
        if (idx < 0)
            return;
        list[idx] = snapshotCurrent(list[idx].name, id);
        store.presets = list;
    }

    function applyPreset(id: string): void {
        const preset = (store.presets ?? []).find(entry => entry.id === id);
        if (!preset)
            return;
        if (preset.group)
            Settings.sekaiGroup = preset.group;
        Settings.sekaiDark = Boolean(preset.dark);
        Settings.barEdge = preset.barEdge || "auto";
        if (preset.widgets) {
            const layouts = Object.assign({}, store.layouts ?? {});
            layouts[preset.rice] = preset.widgets;
            store.layouts = layouts;
        }
        const wallpapers = Object.assign({}, Settings.wallpapers);
        wallpapers[preset.rice] = preset.wallpaper ?? "";
        Settings.wallpapers = wallpapers;
        const lockWallpapers = Object.assign({}, Settings.lockWallpapers);
        lockWallpapers[preset.rice] = preset.lockWallpaper ?? "";
        Settings.lockWallpapers = lockWallpapers;
    }

    function deletePreset(id: string): void {
        store.presets = (store.presets ?? []).filter(entry => entry.id !== id);
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.local/state/phos/desktop.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: {
            if (!Settings.isGreeter)
                writeAdapter();
        }
        onLoadFailed: error => {
            if (!Settings.isGreeter && error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: store
            property var layouts: ({})
            property var presets: []
        }
    }
}
