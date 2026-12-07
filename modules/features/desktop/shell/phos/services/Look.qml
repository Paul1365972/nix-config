pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "LookModel.js" as LookModel
import "../theme/Presets.js" as Presets
import "../theme/Styles.js" as Styles
import "../bar/Modules.js" as Modules
import "../desktop/Widgets.js" as Widgets

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property var builtIn: LookModel.presets(Presets.builtIn(`${home}/Pictures/Wallpapers`)).map(preset => Object.assign(preset, { builtIn: true }))
    readonly property var saved: LookModel.presets(stored.presets)
    readonly property var presets: builtIn.concat(saved)

    property var stored: read() ?? ({})
    property bool present: false
    property var staged: null
    property var past: []
    property var future: []
    property bool travelling: false
    property bool gesture: false
    property bool gestureRemembered: false

    readonly property int historyLimit: 60
    readonly property bool canUndo: past.length > 0 && staged === null
    readonly property bool canRedo: future.length > 0 && staged === null

    readonly property string currentJson: JSON.stringify(LookModel.look(stored.current))
    readonly property var current: JSON.parse(currentJson)
    readonly property var target: staged ?? current
    readonly property var preset: presets.find(candidate => candidate.id === current.presetId) ?? null
    readonly property bool modified: preset === null || LookModel.signature(preset) !== LookModel.signature(current)

    readonly property string styleKey: current.style
    readonly property string paletteKey: current.palette
    readonly property string barJson: JSON.stringify(current.bar)
    readonly property var bar: JSON.parse(barJson)
    readonly property string widgetsJson: JSON.stringify(current.widgets)
    readonly property var widgets: JSON.parse(widgetsJson)
    readonly property string wallpaper: current.wallpaper
    readonly property string lockWallpaper: current.lockWallpaper
    readonly property bool dock: current.dock
    readonly property bool accentFromWallpaper: current.accentFromWallpaper
    readonly property bool allWidgetsLocked: {
        const shown = Object.values(widgets).filter(placement => placement.visible);
        return shown.length > 0 && shown.every(placement => placement.locked);
    }

    function wear(given: var): void {
        const next = LookModel.look(given);
        if (JSON.stringify(next) !== JSON.stringify(target))
            staged = next;
    }

    function read(): var {
        try {
            const parsed = JSON.parse(file.text());
            return parsed !== null && typeof parsed === "object" ? parsed : null;
        } catch (error) {
            return null;
        }
    }

    function write(look: var, userPresets: var): void {
        const before = currentJson;
        stored = { current: look, presets: userPresets };
        file.setText(JSON.stringify(stored, null, 4));
        remember(before);
    }

    function remember(before: string): void {
        if (before === currentJson || travelling || (gesture && gestureRemembered))
            return;
        past = past.concat([before]).slice(-historyLimit);
        future = [];
        gestureRemembered = gesture;
    }

    function beginGesture(): void {
        gesture = true;
        gestureRemembered = false;
    }

    function endGesture(): void {
        if (gestureRemembered && past[past.length - 1] === currentJson)
            past = past.slice(0, -1);
        gesture = false;
    }

    function restore(json: string): void {
        const look = JSON.parse(json);
        travelling = true;
        if (look.style === current.style)
            write(look, saved);
        else
            wear(look);
        travelling = staged !== null;
    }

    function undo(): void {
        if (!canUndo)
            return;
        const json = past[past.length - 1];
        past = past.slice(0, -1);
        future = future.concat([currentJson]);
        restore(json);
    }

    function redo(): void {
        if (!canRedo)
            return;
        const json = future[future.length - 1];
        future = future.slice(0, -1);
        past = past.concat([currentJson]);
        restore(json);
    }

    function commit(): void {
        if (staged === null)
            return;
        write(staged, saved);
        staged = null;
        travelling = false;
    }

    function replace(look: var, userPresets: var): void {
        if (staged === null) {
            write(look, userPresets);
            return;
        }
        staged = look;
        write(current, userPresets);
    }

    function change(patch: var): void {
        replace(LookModel.look(Object.assign({}, target, patch)), saved);
    }

    function wornAs(id: string): var {
        return LookModel.look(Object.assign({}, target, { presetId: id }));
    }

    function applyPreset(id: string): void {
        const chosen = presets.find(candidate => candidate.id === id);
        if (chosen)
            wear(LookModel.wearing(chosen));
    }

    function cycle(delta: int): void {
        const index = presets.findIndex(candidate => candidate.id === target.presetId);
        applyPreset(presets[index < 0 ? 0 : (index + delta + presets.length) % presets.length].id);
    }

    function saveAs(name: string): void {
        const id = `p-${Date.now()}`;
        replace(wornAs(id), saved.concat([LookModel.preset(target, id, name.trim() || `${Styles.find(target.style).name} look`)]));
    }

    function overwrite(id: string): void {
        replace(wornAs(id), saved.map(candidate => candidate.id === id ? LookModel.preset(target, id, candidate.name) : candidate));
    }

    function remove(id: string): void {
        replace(target, saved.filter(candidate => candidate.id !== id));
    }

    function setStyle(key: string): void {
        if (key !== target.style && Styles.list.some(style => style.key === key))
            wear(Object.assign({}, target, { style: key }));
    }

    function setPalette(key: string): void {
        if (Styles.find(target.style).palettes.includes(key))
            change({ palette: key });
    }

    function setDock(shown: bool): void {
        change({ dock: shown });
    }

    function setAccentFromWallpaper(enabled: bool): void {
        change({ accentFromWallpaper: enabled });
    }

    function setWallpaper(path: string): void {
        change({ wallpaper: path });
    }

    function setLockWallpaper(path: string): void {
        change({ lockWallpaper: path });
    }

    function setBarEdge(edge: string): void {
        change({ bar: Object.assign({}, target.bar, { edge: edge }) });
    }

    function setBarShell(shell: string): void {
        change({ bar: Object.assign({}, target.bar, { shell: shell }) });
    }

    function moveModule(id: string, zone: string, index: int): void {
        change({ bar: LookModel.withModule(target.bar, id, zone, index) });
    }

    function showModule(id: string, zone: string): void {
        moveModule(id, zone, target.bar.zones[zone].length);
    }

    function hideModule(id: string): void {
        change({ bar: LookModel.withModule(target.bar, id, "", 0) });
    }

    function moduleSettings(id: string): var {
        return LookModel.settings(Modules.find(id), bar.modules[id], Styles.find(styleKey).moduleFaces[id]);
    }

    function setModuleFace(id: string, face: string): void {
        change({ bar: LookModel.withModuleSettings(target.bar, id, { face: face }) });
    }

    function setModuleOption(id: string, key: string, value: var): void {
        change({ bar: LookModel.withModuleSettings(target.bar, id, { options: { [key]: value } }) });
    }

    function resetBar(): void {
        change({ bar: Styles.find(target.style).defaults.bar });
    }

    function hasModule(id: string): bool {
        return LookModel.zoneNames.some(zone => bar.zones[zone].includes(id));
    }

    function changeWidget(id: string, patch: var): void {
        change({ widgets: Object.assign({}, target.widgets, { [id]: Object.assign({}, target.widgets[id], patch) }) });
    }

    function setWidgetPosition(id: string, x: real, y: real): void {
        changeWidget(id, { x: x, y: y });
    }

    function setWidgetVisible(id: string, visible: bool): void {
        changeWidget(id, { visible: visible });
    }

    function setWidgetLocked(id: string, locked: bool): void {
        changeWidget(id, { locked: locked });
    }

    function widgetSettings(id: string): var {
        return LookModel.settings(Widgets.find(id), widgets[id], Styles.find(styleKey).widgetFaces[id]);
    }

    function setWidgetFace(id: string, face: string): void {
        changeWidget(id, { face: face });
    }

    function setWidgetOption(id: string, key: string, value: var): void {
        changeWidget(id, { options: Object.assign({}, target.widgets[id].options, { [key]: value }) });
    }

    function setAllWidgetsLocked(locked: bool): void {
        const next = {};
        for (const widget of Widgets.list)
            next[widget.id] = Object.assign({}, target.widgets[widget.id], { locked: locked });
        change({ widgets: next });
    }

    function resetWidgets(): void {
        change({ widgets: Styles.find(target.style).defaults.widgets });
    }

    function legacyStyle(): string {
        try {
            return JSON.parse(legacySettings.text()).rice ?? "";
        } catch (error) {
            return "";
        }
    }

    IpcHandler {
        target: "look"
        function apply(presetId: string): void { root.applyPreset(presetId); }
        function next(): void { root.cycle(1); }
        function style(key: string): void { root.setStyle(key); }
        function palette(key: string): void { root.setPalette(key); }
        function undo(): void { root.undo(); }
        function redo(): void { root.redo(); }
    }

    FileView {
        id: legacySettings
        path: `${root.home}/.local/state/phos/settings.json`
        preload: false
        blockLoading: true
        printErrors: false
    }

    FileView {
        id: file
        path: Settings.isGreeter ? "/var/lib/phos-greeter/look.json" : `${root.home}/.local/state/phos/look.json`
        watchChanges: root.present
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onSaved: root.present = true
        onLoaded: {
            root.present = true;
            root.stored = root.read() ?? root.stored;
        }
        onLoadFailed: error => {
            if (Settings.isGreeter || error !== FileViewError.FileNotFound)
                return;
            root.write(LookModel.wearing(root.builtIn.find(preset => preset.style === root.legacyStyle()) ?? root.builtIn[0]), []);
            root.past = [];
        }
    }
}
