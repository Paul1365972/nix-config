.pragma library
.import "../theme/Styles.js" as Styles
.import "../bar/Modules.js" as Modules
.import "../desktop/Widgets.js" as Widgets

var zoneNames = ["start", "before", "center", "after", "end"];
var shells = ["console", "islands", "pills", "flat"];

function bar(given, fallback) {
    const source = given || fallback;
    const zones = source.zones || fallback.zones;
    const placed = [];
    const arranged = {};
    for (const zone of zoneNames) {
        arranged[zone] = (Array.isArray(zones[zone]) ? zones[zone] : []).filter(id => Modules.find(id) && !placed.includes(id));
        placed.push(...arranged[zone]);
    }
    return {
        edge: source.edge === "top" || source.edge === "bottom" ? source.edge : fallback.edge,
        shell: shells.includes(source.shell) ? source.shell : fallback.shell,
        zones: arranged
    };
}

function widgets(given) {
    const placements = {};
    for (const widget of Widgets.list) {
        const placement = (given || {})[widget.id] || {};
        const measure = (name, home) => Number.isFinite(placement[name]) ? Math.round(placement[name]) : home;
        placements[widget.id] = {
            x: measure("x", widget.x === undefined ? 40 : widget.x),
            y: measure("y", widget.y === undefined ? 80 : widget.y),
            width: measure("width", widget.width),
            height: measure("height", widget.height),
            visible: placement.visible === true,
            locked: placement.locked === true
        };
    }
    return placements;
}

function look(given) {
    const source = given || {};
    const style = Styles.find(source.style);
    const defaults = style.defaults;
    const text = value => typeof value === "string" ? value : "";
    return {
        presetId: text(source.presetId),
        style: style.key,
        palette: style.palettes.includes(source.palette) ? source.palette : defaults.palette,
        bar: bar(source.bar, defaults.bar),
        widgets: widgets(source.widgets || defaults.widgets),
        wallpaper: text(source.wallpaper),
        lockWallpaper: text(source.lockWallpaper),
        dock: typeof source.dock === "boolean" ? source.dock : defaults.dock,
        accentFromWallpaper: source.accentFromWallpaper === true
    };
}

function wearing(preset) {
    return look(Object.assign({}, preset, { presetId: preset.id }));
}

function preset(given, id, name) {
    const parts = look(given);
    delete parts.presetId;
    return Object.assign({ id: id, name: name }, parts);
}

function presets(given) {
    return Array.isArray(given)
        ? given.filter(entry => entry && typeof entry.id === "string").map(entry => preset(entry, entry.id, typeof entry.name === "string" ? entry.name : entry.id))
        : [];
}

function signature(given) {
    const parts = look(given);
    delete parts.presetId;
    return JSON.stringify(parts);
}

function withModule(currentBar, id, zone, index) {
    const zones = {};
    for (const name of zoneNames)
        zones[name] = currentBar.zones[name].filter(candidate => candidate !== id);
    if (zones[zone])
        zones[zone].splice(Math.max(0, Math.min(zones[zone].length, index)), 0, id);
    return Object.assign({}, currentBar, { zones: zones });
}
