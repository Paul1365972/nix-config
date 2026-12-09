.pragma library

var margin = 12;
var sides = ["start", "center", "end"];
var rowNames = { start: "Top", center: "Middle", end: "Bottom" };
var columnNames = { start: "left", center: "center", end: "right" };
var horizontalArrows = { start: "←", center: "↔", end: "→" };
var verticalArrows = { start: "↑", center: "↕", end: "↓" };

function desk(width, height, barReach, barBottom) {
    return { x: 0, y: barBottom ? 0 : barReach, width: width, height: Math.max(0, height - barReach) };
}

function fit(start, size, deskStart, deskSize) {
    var low = deskStart + margin;
    var high = Math.max(low, deskStart + deskSize - size - margin);
    return Math.round(Math.max(low, Math.min(high, start)));
}

function side(start, size, deskStart, deskSize) {
    var third = deskSize > 0 ? Math.floor((start + size / 2 - deskStart) / deskSize * 3) : 0;
    return sides[Math.max(0, Math.min(2, third))];
}

function gap(anchor, start, size, deskStart, deskSize) {
    if (anchor === "start")
        return start - deskStart;
    if (anchor === "end")
        return deskStart + deskSize - start - size;
    return start + size / 2 - deskStart - deskSize / 2;
}

function place(anchor, offset, size, deskStart, deskSize) {
    if (anchor === "start")
        return fit(deskStart + offset, size, deskStart, deskSize);
    if (anchor === "end")
        return fit(deskStart + deskSize - offset - size, size, deskStart, deskSize);
    return fit(deskStart + (deskSize - size) / 2 + offset, size, deskStart, deskSize);
}

function pinned(rect, desk, anchor) {
    return {
        anchor: { x: anchor.x, y: anchor.y },
        offset: {
            x: gap(anchor.x, rect.x, rect.width, desk.x, desk.width),
            y: gap(anchor.y, rect.y, rect.height, desk.y, desk.height)
        }
    };
}

function anchored(rect, desk) {
    return pinned(rect, desk, {
        x: side(rect.x, rect.width, desk.x, desk.width),
        y: side(rect.y, rect.height, desk.y, desk.height)
    });
}

function resolved(placement, desk, size) {
    return {
        x: place(placement.anchor.x, placement.offset.x, size.width, desk.x, desk.width),
        y: place(placement.anchor.y, placement.offset.y, size.height, desk.y, desk.height)
    };
}

function anchorName(anchor) {
    return anchor.x === "center" && anchor.y === "center" ? "Center" : rowNames[anchor.y] + " " + columnNames[anchor.x];
}

function cornerAlong(anchor, start, size) {
    return anchor === "start" ? start : anchor === "end" ? start + size : start + size / 2;
}

function corner(rect, anchor) {
    return { x: cornerAlong(anchor.x, rect.x, rect.width), y: cornerAlong(anchor.y, rect.y, rect.height) };
}

function gapLine(anchor, start, size, deskStart, deskSize, orientation, across) {
    var edge = cornerAlong(anchor, start, size);
    var reference = anchor === "start" ? deskStart : anchor === "end" ? deskStart + deskSize : deskStart + deskSize / 2;
    if (Math.abs(edge - reference) < 0.5)
        return [];
    return [{ orientation: orientation, pos: across, start: Math.min(edge, reference), end: Math.max(edge, reference) }];
}

function gaps(rect, desk, pin) {
    var point = corner(rect, pin.anchor);
    return gapLine(pin.anchor.x, rect.x, rect.width, desk.x, desk.width, "h", point.y)
        .concat(gapLine(pin.anchor.y, rect.y, rect.height, desk.y, desk.height, "v", point.x));
}

function gapText(anchor, offset) {
    var pixels = Math.round(offset);
    return anchor === "center" && pixels > 0 ? "+" + pixels : anchor === "center" && pixels < 0 ? "−" + -pixels : String(pixels);
}

function readout(pin) {
    return horizontalArrows[pin.anchor.x] + " " + gapText(pin.anchor.x, pin.offset.x)
        + "   " + verticalArrows[pin.anchor.y] + " " + gapText(pin.anchor.y, pin.offset.y);
}

function snap(moving, others, desk) {
    var x = moving.x;
    var y = moving.y;
    var w = moving.width;
    var h = moving.height;
    var widgetPull = 10;
    var gridStep = 20;
    var gridPull = 7;

    var xEdges = [desk.x + margin, desk.x + desk.width - margin];
    var xCenters = [desk.x + desk.width / 2];
    var yEdges = [desk.y + margin, desk.y + desk.height - margin];
    var yCenters = [desk.y + desk.height / 2];

    for (var i = 0; i < others.length; i++) {
        var o = others[i];
        xEdges.push(o.x, o.x + o.width);
        xCenters.push(o.x + o.width / 2);
        yEdges.push(o.y, o.y + o.height);
        yCenters.push(o.y + o.height / 2);
    }

    for (var pass = 0; pass < 4; pass++) {
        var snappedX = false;
        var bestDx = widgetPull + 1;
        var nextX = x;

        for (var xi = 0; xi < xEdges.length; xi++) {
            var tx = xEdges[xi];
            var dLeft = Math.abs(x - tx);
            if (dLeft < bestDx) { bestDx = dLeft; nextX = tx; snappedX = true; }
            var dRight = Math.abs((x + w) - tx);
            if (dRight < bestDx) { bestDx = dRight; nextX = tx - w; snappedX = true; }
        }
        for (var xc = 0; xc < xCenters.length; xc++) {
            var dCx = Math.abs((x + w / 2) - xCenters[xc]);
            if (dCx < bestDx) { bestDx = dCx; nextX = xCenters[xc] - w / 2; snappedX = true; }
        }
        if (!snappedX) {
            var gx = desk.x + Math.round((x - desk.x) / gridStep) * gridStep;
            if (Math.abs(x - gx) <= gridPull)
                nextX = gx;
        }

        var snappedY = false;
        var bestDy = widgetPull + 1;
        var nextY = y;

        for (var yi = 0; yi < yEdges.length; yi++) {
            var ty = yEdges[yi];
            var dTop = Math.abs(y - ty);
            if (dTop < bestDy) { bestDy = dTop; nextY = ty; snappedY = true; }
            var dBot = Math.abs((y + h) - ty);
            if (dBot < bestDy) { bestDy = dBot; nextY = ty - h; snappedY = true; }
        }
        for (var yc = 0; yc < yCenters.length; yc++) {
            var dCy = Math.abs((y + h / 2) - yCenters[yc]);
            if (dCy < bestDy) { bestDy = dCy; nextY = yCenters[yc] - h / 2; snappedY = true; }
        }
        if (!snappedY) {
            var gy = desk.y + Math.round((y - desk.y) / gridStep) * gridStep;
            if (Math.abs(y - gy) <= gridPull)
                nextY = gy;
        }

        var clampedX = fit(nextX, w, desk.x, desk.width);
        var clampedY = fit(nextY, h, desk.y, desk.height);
        if (clampedX === x && clampedY === y)
            break;
        x = clampedX;
        y = clampedY;
    }

    var finalRect = { x: x, y: y, width: w, height: h };
    return {
        x: x,
        y: y,
        guides: relations(finalRect, others, desk)
    };
}

function relations(rect, others, desk) {
    var guides = [];
    var tol = 1.5;
    var deskCenterX = desk.x + desk.width / 2;
    var deskCenterY = desk.y + desk.height / 2;

    if (Math.abs((rect.x + rect.width / 2) - deskCenterX) <= tol)
        guides.push({ orientation: "v", pos: deskCenterX, start: desk.y, end: desk.y + desk.height, label: "CENTER" });
    if (Math.abs((rect.y + rect.height / 2) - deskCenterY) <= tol)
        guides.push({ orientation: "h", pos: deskCenterY, start: desk.x, end: desk.x + desk.width, label: "MIDDLE" });

    for (var i = 0; i < others.length; i++) {
        var o = others[i];
        var minY = Math.min(rect.y, o.y);
        var maxY = Math.max(rect.y + rect.height, o.y + o.height);
        var minX = Math.min(rect.x, o.x);
        var maxX = Math.max(rect.x + rect.width, o.x + o.width);

        if (Math.abs(rect.x - o.x) <= tol)
            guides.push({ orientation: "v", pos: o.x, start: minY, end: maxY, label: "LEFT" });
        if (Math.abs((rect.x + rect.width) - (o.x + o.width)) <= tol)
            guides.push({ orientation: "v", pos: o.x + o.width, start: minY, end: maxY, label: "RIGHT" });
        if (Math.abs((rect.x + rect.width / 2) - (o.x + o.width / 2)) <= tol)
            guides.push({ orientation: "v", pos: o.x + o.width / 2, start: minY, end: maxY, label: "CENTER" });
        if (Math.abs(rect.x - (o.x + o.width)) <= tol || Math.abs((rect.x + rect.width) - o.x) <= tol)
            guides.push({ orientation: "v", pos: Math.abs(rect.x - (o.x + o.width)) <= tol ? rect.x : rect.x + rect.width, start: minY, end: maxY, label: "FLUSH" });

        if (Math.abs(rect.y - o.y) <= tol)
            guides.push({ orientation: "h", pos: o.y, start: minX, end: maxX, label: "TOP" });
        if (Math.abs((rect.y + rect.height) - (o.y + o.height)) <= tol)
            guides.push({ orientation: "h", pos: o.y + o.height, start: minX, end: maxX, label: "BOTTOM" });
        if (Math.abs((rect.y + rect.height / 2) - (o.y + o.height / 2)) <= tol)
            guides.push({ orientation: "h", pos: o.y + o.height / 2, start: minX, end: maxX, label: "MIDDLE" });
        if (Math.abs(rect.y - (o.y + o.height)) <= tol || Math.abs((rect.y + rect.height) - o.y) <= tol)
            guides.push({ orientation: "h", pos: Math.abs(rect.y - (o.y + o.height)) <= tol ? rect.y : rect.y + rect.height, start: minX, end: maxX, label: "FLUSH" });

        if (Math.abs(rect.width - o.width) <= tol && (Math.abs(rect.x - o.x) <= tol || Math.abs((rect.x + rect.width) - (o.x + o.width)) <= tol))
            guides.push({ orientation: "h", pos: rect.y - 8, start: rect.x, end: rect.x + rect.width, label: "= SAME WIDTH" });
        if (Math.abs(rect.height - o.height) <= tol && (Math.abs(rect.y - o.y) <= tol || Math.abs((rect.y + rect.height) - (o.y + o.height)) <= tol))
            guides.push({ orientation: "v", pos: rect.x - 8, start: rect.y, end: rect.y + rect.height, label: "= SAME HEIGHT" });
    }

    return guides.slice(0, 8);
}
