.pragma library
.import "DisplayMath.js" as DisplayMath

var modes = [
    { key: "laptop", label: "Laptop only", action: "Use only the laptop screen", icon: "laptop_mac" },
    { key: "mirror", label: "Mirror", action: "Mirror the displays", icon: "screen_share" },
    { key: "extend", label: "Extend", action: "Extend the desktop across the displays", icon: "desktop_windows" },
    { key: "external", label: "External only", action: "Use only the external display", icon: "tv" }
];

function names(monitors) {
    return monitors.map(function (monitor) { return monitor.name; });
}

function available(monitors) {
    if (monitors.length < 2)
        return [];
    var hasBuiltIn = monitors.some(function (monitor) { return monitor.builtIn; });
    var hasExternal = monitors.some(function (monitor) { return !monitor.builtIn; });
    return modes.filter(function (mode) {
        return mode.key === "mirror" || mode.key === "extend" || (hasBuiltIn && hasExternal);
    });
}

function modeOf(layout, monitors) {
    var offered = available(monitors).map(function (mode) { return mode.key; });
    return offered.indexOf(layout.mode) >= 0 ? layout.mode : "extend";
}

function defaultSource(monitors) {
    var externals = monitors.filter(function (monitor) { return !monitor.builtIn; });
    var candidates = (externals.length > 0 ? externals : monitors).map(function (monitor) { return monitor.name; }).sort();
    return candidates[0] || "";
}

function sourceOf(layout, monitors) {
    return names(monitors).indexOf(layout.source) >= 0 ? layout.source : defaultSource(monitors);
}

function specsOf(layout, monitors) {
    return monitors.map(function (monitor) {
        return layout.specs.filter(function (spec) { return spec.name === monitor.name; })[0] || monitor.spec;
    });
}

function canvasNames(layout, monitors) {
    if (monitors.length < 2)
        return names(monitors);
    var mode = modeOf(layout, monitors);
    if (mode === "mirror")
        return [sourceOf(layout, monitors)];
    return monitors.filter(function (monitor) {
        return mode === "extend" || (mode === "laptop") === monitor.builtIn;
    }).map(function (monitor) { return monitor.name; });
}

function outputs(layout, monitors) {
    var mirrored = modeOf(layout, monitors) === "mirror";
    var source = sourceOf(layout, monitors);
    var specs = specsOf(layout, monitors);
    var litNames = canvasNames(layout, monitors);
    var placed = DisplayMath.repack(specs.filter(function (spec) { return litNames.indexOf(spec.name) >= 0; }));
    return specs.map(function (spec) {
        var canvas = placed.filter(function (candidate) { return candidate.name === spec.name; })[0];
        if (canvas)
            return Object.assign({}, canvas, { disabled: false, mirror: "" });
        if (mirrored)
            return Object.assign({}, spec, { x: 0, y: 0, disabled: false, mirror: source });
        return Object.assign({}, spec, { disabled: true, mirror: "" });
    });
}

function canvases(outputs) {
    return outputs.filter(function (output) { return !output.disabled && output.mirror === ""; });
}

function comfortable(monitors) {
    return {
        mode: "extend",
        source: defaultSource(monitors),
        specs: DisplayMath.repack(monitors.map(function (monitor) {
            return Object.assign({}, monitor.spec, { scale: DisplayMath.comfortableScale(monitor) });
        }))
    };
}

function withMode(layout, mode) {
    return Object.assign({}, layout, { mode: mode });
}

function withSource(layout, source) {
    return Object.assign({}, layout, { source: source });
}

function withSpec(layout, monitors, name, patch) {
    return Object.assign({}, layout, {
        specs: specsOf(layout, monitors).map(function (spec) { return spec.name === name ? Object.assign({}, spec, patch) : spec; })
    });
}

function arranged(layout, monitors, movedName, x, y, pull) {
    var moved = DisplayMath.arrange(canvases(outputs(layout, monitors)), movedName, x, y, pull);
    return Object.assign({}, layout, {
        specs: specsOf(layout, monitors).map(function (spec) {
            var placed = moved.filter(function (candidate) { return candidate.name === spec.name; })[0];
            return placed ? Object.assign({}, spec, { x: placed.x, y: placed.y }) : spec;
        })
    });
}

function lit(outputs, name) {
    return outputs.some(function (output) { return output.name === name && !output.disabled; });
}

function darkensWatchedScreen(before, after, monitors) {
    var builtIn = monitors.filter(function (monitor) { return monitor.builtIn; });
    var watched = builtIn.length > 0 ? builtIn : monitors;
    return watched.some(function (monitor) { return lit(before, monitor.name) && !lit(after, monitor.name); });
}

function luaString(text) {
    return '"' + String(text).replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\n/g, " ") + '"';
}

function luaRule(output) {
    return "hl.monitor({ " + [
        "output = " + luaString(output.name),
        "disabled = " + (output.disabled ? "true" : "false"),
        "mode = " + luaString(DisplayMath.modeText(output.width, output.height, output.refresh)),
        "position = " + luaString(Math.round(output.x) + "x" + Math.round(output.y)),
        "scale = " + luaString(Number(output.scale.toFixed(6))),
        "transform = " + output.transform,
        "mirror = " + luaString(output.mirror),
        "bitdepth = " + (output.tenBit ? 10 : 8)
    ].join(", ") + " })";
}

function luaRelease(name) {
    return "hl.monitor({ output = " + luaString(name) + ", disabled = false, mirror = \"\" })";
}

function lua(outputs, departed) {
    var litFirst = outputs.filter(function (output) { return !output.disabled; })
        .concat(outputs.filter(function (output) { return output.disabled; }));
    return litFirst.map(luaRule).concat(departed.map(luaRelease)).join("\n");
}

function signature(output) {
    if (output.disabled)
        return "off";
    return luaRule(output.mirror === "" ? output : Object.assign({}, output, { x: 0, y: 0 }));
}

function sameOutputs(a, b) {
    return a.length === b.length && a.every(function (output) {
        var other = b.filter(function (candidate) { return candidate.name === output.name; })[0];
        return other !== undefined && signature(other) === signature(output);
    });
}

function layoutFrom(monitors, record) {
    if (!record || !Array.isArray(record.displays))
        return null;
    var byIdentity = {};
    record.displays.forEach(function (display) { byIdentity[display.identity] = display.spec; });
    var source = monitors.filter(function (monitor) { return monitor.identity === record.source; })[0];
    return {
        mode: record.mode,
        source: source ? source.name : defaultSource(monitors),
        specs: monitors.map(function (monitor) {
            return Object.assign({}, monitor.spec, byIdentity[monitor.identity] || {}, { name: monitor.name });
        })
    };
}

function recordOf(monitors, layout) {
    var identityOf = {};
    monitors.forEach(function (monitor) { identityOf[monitor.name] = monitor.identity; });
    return {
        mode: modeOf(layout, monitors),
        source: identityOf[sourceOf(layout, monitors)] || "",
        displays: specsOf(layout, monitors).map(function (spec) {
            var stored = Object.assign({}, spec);
            delete stored.name;
            return { identity: identityOf[spec.name], spec: stored };
        })
    };
}

function displayName(monitor) {
    return monitor.builtIn ? "Laptop screen" : monitor.title;
}
