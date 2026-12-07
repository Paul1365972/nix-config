.pragma library
.import "../theme/Styles.js" as Styles
.import "../bar/Modules.js" as Modules
.import "../desktop/Widgets.js" as Widgets

var zoneNames = ["start", "before", "center", "after", "end"];
var shells = ["console", "islands", "pills", "flat"];

function accepts(option, value) {
    if (option.type === "bool")
        return typeof value === "boolean";
    if (option.type === "number")
        return Number.isFinite(value);
    return option.choices.some(choice => choice.key === value);
}

function optionValue(option, value) {
    if (!accepts(option, value))
        return option.default;
    if (option.type !== "number")
        return value;
    const low = option.min === undefined ? -Infinity : option.min;
    const high = option.max === undefined ? Infinity : option.max;
    return Math.max(low, Math.min(high, Math.round(value)));
}

function settings(entry, given, styleFace) {
    const source = given || {};
    const offer = entry || {};
    const faces = offer.faces || [];
    const offered = key => faces.some(face => face.key === key);
    const options = {};
    for (const option of offer.options || [])
        options[option.key] = optionValue(option, (source.options || {})[option.key]);
    return {
        face: offered(source.face) ? source.face : offered(styleFace) ? styleFace : faces.length > 0 ? faces[0].key : "",
        options: options
    };
}

function chosen(entry, given, styleFace) {
    const wanted = settings(entry, given, styleFace);
    const standard = settings(entry, null, styleFace);
    const kept = {};
    const options = {};
    for (const key in wanted.options) {
        if (wanted.options[key] !== standard.options[key])
            options[key] = wanted.options[key];
    }
    if (wanted.face !== standard.face)
        kept.face = wanted.face;
    if (Object.keys(options).length > 0)
        kept.options = options;
    return kept;
}

function patched(given, patch) {
    const source = given || {};
    return {
        face: patch.face === undefined ? source.face : patch.face,
        options: Object.assign({}, source.options, patch.options)
    };
}

function bar(given, style) {
    const fallback = style.defaults.bar;
    const source = given || fallback;
    const zones = source.zones || fallback.zones;
    const placed = [];
    const arranged = {};
    for (const zone of zoneNames) {
        arranged[zone] = (Array.isArray(zones[zone]) ? zones[zone] : []).filter(id => Modules.find(id) && !placed.includes(id));
        placed.push(...arranged[zone]);
    }
    const modules = {};
    for (const module of Modules.list) {
        const kept = chosen(module, (source.modules || {})[module.id], style.moduleFaces[module.id]);
        if (Object.keys(kept).length > 0)
            modules[module.id] = kept;
    }
    return {
        edge: source.edge === "top" || source.edge === "bottom" ? source.edge : fallback.edge,
        shell: shells.includes(source.shell) ? source.shell : fallback.shell,
        zones: arranged,
        modules: modules
    };
}

function widgets(given, style) {
    const placements = {};
    for (const widget of Widgets.list) {
        const placement = (given || {})[widget.id] || {};
        const measure = (name, home) => Number.isFinite(placement[name]) ? Math.round(placement[name]) : home;
        placements[widget.id] = Object.assign({
            x: measure("x", widget.x === undefined ? 40 : widget.x),
            y: measure("y", widget.y === undefined ? 80 : widget.y),
            width: measure("width", widget.width),
            height: measure("height", widget.height),
            visible: placement.visible === true,
            locked: placement.locked === true
        }, chosen(widget, placement, style.widgetFaces[widget.id]));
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
        bar: bar(source.bar, style),
        widgets: widgets(source.widgets || defaults.widgets, style),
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

function zoneOf(currentBar, id) {
    return zoneNames.find(zone => currentBar.zones[zone].includes(id)) || "";
}

function withModule(currentBar, id, zone, index) {
    const zones = {};
    for (const name of zoneNames)
        zones[name] = currentBar.zones[name].filter(candidate => candidate !== id);
    if (zones[zone])
        zones[zone].splice(Math.max(0, Math.min(zones[zone].length, index)), 0, id);
    return Object.assign({}, currentBar, { zones: zones });
}

function withModuleSettings(currentBar, id, patch) {
    return Object.assign({}, currentBar, { modules: Object.assign({}, currentBar.modules, { [id]: patched(currentBar.modules[id], patch) }) });
}

function parsed(option, text) {
    if (option.type === "bool")
        return text === "true" ? true : text === "false" ? false : undefined;
    return option.type === "number" ? Number(text) : text;
}
