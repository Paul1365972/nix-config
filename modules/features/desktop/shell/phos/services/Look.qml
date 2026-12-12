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
    readonly property var saved: LookModel.presets(document.presets)
    readonly property var presets: builtIn.concat(saved)

    property var stored: read() ?? ({})
    property bool present: false
    property var past: []
    property var future: []
    property var draft: null
    property bool comparing: false
    readonly property bool editing: draft !== null
    readonly property var document: draft ?? stored
    readonly property bool reduceMotion: (comparing ? stored : document).reduceMotion ?? false
    readonly property bool changed: editing && JSON.stringify(draft) !== JSON.stringify(stored)
    property var previewBar: null

    readonly property int historyLimit: 60
    readonly property bool canUndo: past.length > 0
    readonly property bool canRedo: future.length > 0

    readonly property string currentJson: JSON.stringify(LookModel.look(comparing ? stored.current : document.current))
    readonly property var current: JSON.parse(currentJson)
    readonly property var preset: presets.find(candidate => candidate.id === current.presetId) ?? null
    readonly property bool modified: preset === null || LookModel.signature(preset) !== LookModel.signature(current)

    readonly property string styleKey: current.style
    readonly property string paletteKey: current.palette
    readonly property string barJson: JSON.stringify(current.bar)
    readonly property var bar: previewBar ?? JSON.parse(barJson)
    readonly property string widgetsJson: JSON.stringify(current.widgets)
    readonly property var widgets: JSON.parse(widgetsJson)
    readonly property string wallpaper: current.wallpaper
    readonly property string lockWallpaper: current.lockWallpaper
    readonly property bool accentFromWallpaper: current.accentFromWallpaper
    readonly property bool allWidgetsLocked: {
        const shown = Object.values(widgets).filter(placement => placement.visible);
        return shown.length > 0 && shown.every(placement => placement.locked);
    }

    signal aboutToWear
    signal worn

    function wear(given: var): void {
        const next = LookModel.look(given);
        if (JSON.stringify(next) === currentJson)
            return;
        aboutToWear();
        write(next, saved);
        worn();
    }

    function read(): var {
        try {
            const parsed = JSON.parse(file.text());
            return parsed !== null && typeof parsed === "object" ? parsed : null;
        } catch (error) {
            return null;
        }
    }

    function beginEdit(): void {
        if (editing)
            return;
        draft = stored;
        past = [];
        future = [];
    }

    function finishEdit(save: bool): void {
        comparing = false;
        previewBar = null;
        if (save && changed)
            persist(draft);
        draft = null;
        past = [];
        future = [];
    }

    function persist(next: var): void {
        stored = next;
        file.setText(JSON.stringify(next, null, 4));
    }

    function replace(next: var): void {
        if (editing)
            draft = next;
        else
            persist(next);
    }

    function write(look: var, userPresets: var): void {
        record(Object.assign({}, document, { current: look, presets: userPresets }));
    }

    function toggleMotion(): void {
        record(Object.assign({}, document, { reduceMotion: !reduceMotion }));
    }

    function record(next: var): void {
        if (comparing)
            return;
        if (JSON.stringify(next) === JSON.stringify(document))
            return;
        past = past.concat([document]).slice(-historyLimit);
        future = [];
        replace(next);
    }

    function previewModule(id: string, zone: string, index: int): void {
        previewBar = LookModel.withModule(bar, id, zone, index);
    }

    function finishPreview(commit: bool): void {
        if (commit && previewBar && JSON.stringify(previewBar) !== barJson)
            change({ bar: previewBar });
        previewBar = null;
    }

    function restore(next: var): void {
        const switching = next.current?.style !== current.style;
        if (switching)
            aboutToWear();
        replace(next);
        if (switching)
            worn();
    }

    function undo(): void {
        if (!canUndo || comparing)
            return;
        const previous = past[past.length - 1];
        past = past.slice(0, -1);
        future = future.concat([document]);
        restore(previous);
    }

    function redo(): void {
        if (!canRedo || comparing)
            return;
        const next = future[future.length - 1];
        future = future.slice(0, -1);
        past = past.concat([document]);
        restore(next);
    }

    function change(patch: var): void {
        write(LookModel.look(Object.assign({}, current, patch)), saved);
    }

    function wornAs(id: string): var {
        return LookModel.look(Object.assign({}, current, { presetId: id }));
    }

    function applyPreset(id: string): void {
        const chosen = presets.find(candidate => candidate.id === id);
        if (chosen)
            wear(LookModel.wearing(chosen));
    }

    function cycle(delta: int): void {
        const index = presets.findIndex(candidate => candidate.id === current.presetId);
        applyPreset(presets[index < 0 ? 0 : (index + delta + presets.length) % presets.length].id);
    }

    function saveAs(name: string): void {
        const id = `p-${Date.now()}`;
        write(wornAs(id), saved.concat([LookModel.preset(current, id, name.trim() || `${Styles.find(current.style).name} look`)]));
    }

    function overwrite(id: string): void {
        write(wornAs(id), saved.map(candidate => candidate.id === id ? LookModel.preset(current, id, candidate.name) : candidate));
    }

    function remove(id: string): void {
        write(current.presetId === id ? wornAs("") : current, saved.filter(candidate => candidate.id !== id));
    }

    function setStyle(key: string): void {
        if (key !== current.style && Styles.list.some(style => style.key === key))
            wear(Object.assign({}, current, { style: key }));
    }

    function setPalette(key: string): void {
        if (Styles.find(current.style).palettes.includes(key))
            change({ palette: key });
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
        change({ bar: Object.assign({}, current.bar, { edge: edge }) });
    }

    function setBarShell(shell: string): void {
        change({ bar: Object.assign({}, current.bar, { shell: shell }) });
    }

    function moveModule(id: string, zone: string, index: int): void {
        change({ bar: LookModel.withModule(current.bar, id, zone, index) });
    }

    function showModule(id: string, zone: string): void {
        moveModule(id, zone, current.bar.zones[zone].length);
    }

    function hideModule(id: string): void {
        moveModule(id, "", 0);
    }

    function moduleSettings(id: string): var {
        return LookModel.settings(Modules.find(id), bar.modules[id], Styles.find(styleKey).moduleFaces[id]);
    }

    function setModuleFace(id: string, face: string): void {
        change({ bar: LookModel.withModuleSettings(current.bar, id, { face: face }) });
    }

    function setModuleOption(id: string, key: string, value: var): void {
        change({ bar: LookModel.withModuleSettings(current.bar, id, { options: { [key]: value } }) });
    }

    function resetBar(): void {
        change({ bar: Styles.find(current.style).defaults.bar });
    }

    function hasModule(id: string): bool {
        return LookModel.zoneNames.some(zone => bar.zones[zone].includes(id));
    }

    function changeWidget(id: string, patch: var): void {
        change({ widgets: Object.assign({}, current.widgets, { [id]: Object.assign({}, current.widgets[id], patch) }) });
    }

    function setWidgetPlacement(id: string, placement: var): void {
        changeWidget(id, { anchor: placement.anchor, offset: placement.offset });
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
        changeWidget(id, { options: Object.assign({}, current.widgets[id].options, { [key]: value }) });
    }

    function setAllWidgetsLocked(locked: bool): void {
        const next = {};
        for (const widget of Widgets.list)
            next[widget.id] = Object.assign({}, current.widgets[widget.id], { locked: locked });
        change({ widgets: next });
    }

    function resetWidgets(): void {
        change({ widgets: Styles.find(current.style).defaults.widgets });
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
        atomicWrites: true
        watchChanges: root.present
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onSaved: root.present = true
        onSaveFailed: error => console.warn("Could not save appearance", FileViewError.toString(error))
        onLoaded: {
            root.present = true;
            root.stored = root.read() ?? root.stored;
        }
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound)
                console.warn(`Reading ${path} failed: ${FileViewError.toString(error)}`);
            if (Settings.isGreeter || error !== FileViewError.FileNotFound)
                return;
            root.write(LookModel.wearing(root.builtIn.find(preset => preset.style === root.legacyStyle()) ?? root.builtIn[0]), []);
            root.past = [];
        }
    }
}
