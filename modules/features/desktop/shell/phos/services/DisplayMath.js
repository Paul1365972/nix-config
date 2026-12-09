.pragma library

var niceScales = [1, 1.2, 1.25, 4 / 3, 1.5, 1.6, 5 / 3, 1.75, 1.875, 2, 2.25, 2.4, 2.5, 3];
var comfortablePixelsPerDegree = 40.7;
var rotations = [
    { key: "0", label: "0°" },
    { key: "1", label: "90°" },
    { key: "2", label: "180°" },
    { key: "3", label: "270°" }
];

function parseMode(text) {
    var match = /^(\d+)x(\d+)@([\d.]+)/.exec(text);
    return match ? { width: Number(match[1]), height: Number(match[2]), refresh: Number(match[3]) } : null;
}

function modeText(width, height, refresh) {
    return width + "x" + height + "@" + refresh.toFixed(2);
}

function identity(monitor) {
    return monitor.description || monitor.name;
}

function parse(json) {
    var raw;
    try {
        raw = JSON.parse(json);
    } catch (error) {
        return [];
    }
    if (!Array.isArray(raw))
        return [];

    var nameById = {};
    raw.forEach(function (entry) { nameById[String(entry.id)] = entry.name; });
    var seen = {};
    raw.forEach(function (entry) { seen[identity(entry)] = (seen[identity(entry)] || 0) + 1; });

    return raw.map(function (entry) {
        var modes = (entry.availableModes || []).map(parseMode).filter(Boolean);
        var first = modes[0] || { width: 1920, height: 1080, refresh: 60 };
        var active = entry.width > 0 && entry.height > 0;
        var width = active ? entry.width : first.width;
        var height = active ? entry.height : first.height;
        var refresh = closestRate(modes, width, height, active ? entry.refreshRate : first.refresh);
        return {
            name: entry.name,
            identity: seen[identity(entry)] > 1 ? identity(entry) + "@" + entry.name : identity(entry),
            title: entry.model || entry.description || entry.name,
            builtIn: /^(eDP|LVDS|DSI)/.test(entry.name),
            modes: modes,
            physicalWidth: entry.physicalWidth > 0 ? entry.physicalWidth : 0,
            physicalHeight: entry.physicalHeight > 0 ? entry.physicalHeight : 0,
            spec: {
                name: entry.name,
                width: width,
                height: height,
                refresh: refresh,
                x: entry.x || 0,
                y: entry.y || 0,
                scale: entry.scale > 0 ? entry.scale : 1,
                transform: entry.transform || 0,
                mirror: nameById[String(entry.mirrorOf)] || "",
                disabled: Boolean(entry.disabled),
                tenBit: /2101010/.test(entry.currentFormat || "")
            }
        };
    });
}

function setKey(monitors) {
    return monitors.map(function (monitor) { return monitor.identity; }).sort().join(" + ");
}

function closestRate(modes, width, height, refresh) {
    var best = refresh;
    var bestDistance = Infinity;
    modes.forEach(function (mode) {
        var distance = Math.abs(mode.refresh - refresh);
        if (mode.width === width && mode.height === height && distance < bestDistance) {
            best = mode.refresh;
            bestDistance = distance;
        }
    });
    return best;
}

function resolutions(modes, limit) {
    var seen = {};
    var list = [];
    modes.forEach(function (mode) {
        var key = mode.width + "x" + mode.height;
        if (!seen[key]) {
            seen[key] = true;
            list.push({ key: key, label: mode.width + " × " + mode.height, width: mode.width, height: mode.height });
        }
    });
    list.sort(function (a, b) { return b.width * b.height - a.width * a.height; });
    return list.slice(0, limit);
}

function rates(modes, width, height) {
    var seen = {};
    var list = [];
    modes.forEach(function (mode) {
        var key = mode.refresh.toFixed(2);
        if (mode.width === width && mode.height === height && !seen[key]) {
            seen[key] = true;
            list.push({ key: key, label: Math.round(mode.refresh) + " Hz", refresh: mode.refresh });
        }
    });
    list.sort(function (a, b) { return b.refresh - a.refresh; });
    return list;
}

function scaleKey(scale) {
    return scale.toFixed(4);
}

function scaleLabel(scale) {
    return Math.round(scale * 100) + "%";
}

function scales(width, height, current) {
    var list = niceScales.filter(function (scale) {
        return isWhole(width / scale) && isWhole(height / scale) && height / scale >= 600;
    });
    if (!list.some(function (scale) { return Math.abs(scale - current) < 0.005; }))
        list.push(current);
    list.sort(function (a, b) { return a - b; });
    return list.map(function (scale) { return { key: scaleKey(scale), label: scaleLabel(scale), scale: scale }; });
}

function isWhole(value) {
    return Math.abs(value - Math.round(value)) < 0.01;
}

function nearestScale(width, height, wanted) {
    var best = 1;
    scales(width, height, 1).forEach(function (option) {
        if (Math.abs(option.scale - wanted) < Math.abs(best - wanted))
            best = option.scale;
    });
    return best;
}

function viewingDistanceMillimetres(monitor) {
    return monitor.builtIn ? 500 : 680;
}

function comfortableScale(monitor) {
    if (monitor.physicalWidth <= 0 || monitor.physicalHeight <= 0)
        return 1;
    var spec = monitor.spec;
    var pixelsPerMillimetre = Math.hypot(spec.width, spec.height) / Math.hypot(monitor.physicalWidth, monitor.physicalHeight);
    var pixelsPerDegree = pixelsPerMillimetre * viewingDistanceMillimetres(monitor) * Math.tan(Math.PI / 180);
    return nearestScale(spec.width, spec.height, pixelsPerDegree / comfortablePixelsPerDegree);
}

function comfortableSpecs(monitors) {
    return repack(monitors.map(function (monitor) {
        return Object.assign({}, monitor.spec, { scale: comfortableScale(monitor) });
    }));
}

function logicalSize(spec) {
    var width = Math.round(spec.width / spec.scale);
    var height = Math.round(spec.height / spec.scale);
    return spec.transform % 2 === 1 ? { width: height, height: width } : { width: width, height: height };
}

function rect(spec) {
    var size = logicalSize(spec);
    return { name: spec.name, x: spec.x, y: spec.y, width: size.width, height: size.height };
}

function placed(specs) {
    return specs.filter(function (spec) { return !spec.disabled && spec.mirror === ""; });
}

function bounds(rects) {
    if (rects.length === 0)
        return { x: 0, y: 0, width: 1, height: 1 };
    var left = Math.min.apply(null, rects.map(function (r) { return r.x; }));
    var top = Math.min.apply(null, rects.map(function (r) { return r.y; }));
    var right = Math.max.apply(null, rects.map(function (r) { return r.x + r.width; }));
    var bottom = Math.max.apply(null, rects.map(function (r) { return r.y + r.height; }));
    return { x: left, y: top, width: right - left, height: bottom - top };
}

function overlaps(a, b) {
    return a.x < b.x + b.width && b.x < a.x + a.width && a.y < b.y + b.height && b.y < a.y + a.height;
}

function alignments(moving, other, horizontal) {
    var start = horizontal ? other.x : other.y;
    var span = horizontal ? other.width : other.height;
    var size = horizontal ? moving.width : moving.height;
    return [start, start + span - size, start + (span - size) / 2];
}

function settle(moving, others, pull) {
    if (others.length === 0)
        return { x: 0, y: 0 };

    var best = null;
    var bestDistance = Infinity;

    others.forEach(function (other) {
        var sides = [
            { x: other.x - moving.width, horizontal: false },
            { x: other.x + other.width, horizontal: false },
            { y: other.y - moving.height, horizontal: true },
            { y: other.y + other.height, horizontal: true }
        ];
        sides.forEach(function (side) {
            var free = side.horizontal ? moving.x : moving.y;
            var size = side.horizontal ? moving.width : moving.height;
            var start = side.horizontal ? other.x : other.y;
            var span = side.horizontal ? other.width : other.height;
            var contact = Math.min(size, span) / 4;
            var low = start - size + contact;
            var high = start + span - contact;
            var along = Math.max(low, Math.min(high, free));
            alignments(moving, other, side.horizontal).forEach(function (target) {
                if (Math.abs(target - free) <= pull)
                    along = target;
            });
            var candidate = side.horizontal
                ? { x: Math.round(along), y: side.y, width: moving.width, height: moving.height }
                : { x: side.x, y: Math.round(along), width: moving.width, height: moving.height };
            if (others.some(function (blocker) { return overlaps(candidate, blocker); }))
                return;
            var distance = Math.hypot(candidate.x - moving.x, candidate.y - moving.y);
            if (distance < bestDistance) {
                bestDistance = distance;
                best = candidate;
            }
        });
    });

    return best ? { x: best.x, y: best.y } : { x: moving.x, y: moving.y };
}

function arrange(specs, movedName, x, y, pull) {
    var moved = specs.filter(function (spec) { return spec.name === movedName; })[0];
    var others = placed(specs).filter(function (spec) { return spec.name !== movedName; }).map(rect);
    var size = logicalSize(moved);
    var target = settle({ x: x, y: y, width: size.width, height: size.height }, others, pull);
    return normalize(specs.map(function (spec) {
        return spec.name === movedName ? Object.assign({}, spec, target) : spec;
    }));
}

function withoutBrokenMirrors(specs) {
    var hosts = {};
    specs.forEach(function (spec) { hosts[spec.name] = !spec.disabled && spec.mirror === ""; });
    return specs.map(function (spec) {
        return spec.mirror === "" || (hosts[spec.mirror] && !spec.disabled) ? spec : Object.assign({}, spec, { mirror: "" });
    });
}

function repack(given) {
    var specs = withoutBrokenMirrors(given);
    var result = specs.slice();
    var done = [];
    placed(specs).forEach(function (spec) {
        var current = rect(spec);
        var collides = done.some(function (other) { return overlaps(current, other); });
        var detached = done.length > 0 && !done.some(function (other) { return touches(current, other); });
        if (collides || detached) {
            var target = settle(current, done, 0);
            current.x = target.x;
            current.y = target.y;
            result = result.map(function (entry) {
                return entry.name === spec.name ? Object.assign({}, entry, target) : entry;
            });
        }
        done.push(current);
    });
    return normalize(result);
}

function touches(a, b) {
    var sharesColumn = a.x < b.x + b.width && b.x < a.x + a.width;
    var sharesRow = a.y < b.y + b.height && b.y < a.y + a.height;
    return (sharesRow && (a.x + a.width === b.x || b.x + b.width === a.x))
        || (sharesColumn && (a.y + a.height === b.y || b.y + b.height === a.y));
}

function normalize(specs) {
    var box = bounds(placed(specs).map(rect));
    return specs.map(function (spec) {
        return spec.disabled || spec.mirror !== "" ? spec : Object.assign({}, spec, { x: spec.x - box.x, y: spec.y - box.y });
    });
}

function luaString(text) {
    return '"' + String(text).replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\n/g, " ") + '"';
}

function luaRule(spec) {
    var fields = [
        "output = " + luaString(spec.name),
        "disabled = " + (spec.disabled ? "true" : "false"),
        "mode = " + luaString(modeText(spec.width, spec.height, spec.refresh)),
        "position = " + luaString(Math.round(spec.x) + "x" + Math.round(spec.y)),
        "scale = " + luaString(Number(spec.scale.toFixed(6))),
        "transform = " + spec.transform
    ];
    if (spec.mirror !== "")
        fields.push("mirror = " + luaString(spec.mirror));
    if (spec.tenBit)
        fields.push("bitdepth = 10");
    return "hl.monitor({ " + fields.join(", ") + " })";
}

function lua(specs) {
    var enabledFirst = specs.filter(function (spec) { return !spec.disabled; })
        .concat(specs.filter(function (spec) { return spec.disabled; }));
    return enabledFirst.map(luaRule).join("\n");
}

function sameSpecs(a, b) {
    return lua(a) === lua(b);
}

function specsFor(monitors, saved) {
    var byIdentity = {};
    saved.forEach(function (entry) { byIdentity[entry.identity] = entry; });
    var nameOf = {};
    monitors.forEach(function (monitor) { nameOf[monitor.identity] = monitor.name; });
    return monitors.map(function (monitor) {
        var entry = byIdentity[monitor.identity];
        if (!entry)
            return monitor.spec;
        return Object.assign({}, monitor.spec, entry.spec, {
            name: monitor.name,
            mirror: nameOf[entry.mirrorIdentity] || ""
        });
    });
}

function savedFrom(monitors, specs) {
    var identityOf = {};
    monitors.forEach(function (monitor) { identityOf[monitor.name] = monitor.identity; });
    return specs.map(function (spec) {
        return { identity: identityOf[spec.name], mirrorIdentity: identityOf[spec.mirror] || "", spec: spec };
    });
}
