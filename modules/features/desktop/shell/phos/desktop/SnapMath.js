.pragma library

function snap(moving, others, boundsW, boundsH) {
    var x = moving.x;
    var y = moving.y;
    var w = moving.width;
    var h = moving.height;
    var margin = 12;
    var widgetPull = 10;
    var gridStep = 20;
    var gridPull = 7;

    var xEdges = [margin, boundsW - margin];
    var xCenters = [boundsW / 2];
    var yEdges = [margin, boundsH - margin];
    var yCenters = [boundsH / 2];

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
            var gx = Math.round(x / gridStep) * gridStep;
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
            var gy = Math.round(y / gridStep) * gridStep;
            if (Math.abs(y - gy) <= gridPull)
                nextY = gy;
        }

        var clampedX = Math.max(margin, Math.min(boundsW - w - margin, Math.round(nextX)));
        var clampedY = Math.max(margin, Math.min(boundsH - h - margin, Math.round(nextY)));
        if (clampedX === x && clampedY === y)
            break;
        x = clampedX;
        y = clampedY;
    }

    var finalRect = { x: x, y: y, width: w, height: h };
    return {
        x: x,
        y: y,
        guides: relations(finalRect, others, boundsW, boundsH)
    };
}

function relations(rect, others, boundsW, boundsH) {
    var guides = [];
    var tol = 1.5;

    if (Math.abs((rect.x + rect.width / 2) - boundsW / 2) <= tol)
        guides.push({ orientation: "v", pos: boundsW / 2, start: 0, end: boundsH, label: "CENTER" });
    if (Math.abs((rect.y + rect.height / 2) - boundsH / 2) <= tol)
        guides.push({ orientation: "h", pos: boundsH / 2, start: 0, end: boundsW, label: "MIDDLE" });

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
