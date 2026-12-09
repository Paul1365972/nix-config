.pragma library

var hoverGain = 0.58;
var spareSlots = 2;

function clamp(value, low, high) {
    return Math.max(low, Math.min(high, value));
}

function nearness(offset) {
    var t = clamp(1 - Math.abs(offset), 0, 1);
    return t * t * (3 - 2 * t);
}

function slotsFor(viewWidth, hero, slice, gap, count) {
    var side = Math.ceil(Math.max(0, viewWidth / 2 - hero / 2) / (slice + gap));
    var slots = 2 * (side + spareSlots) + 1;
    return Math.max(0, Math.min(count, slots));
}

function slotIndex(slot, center, slots, count) {
    if (count <= slots)
        return slot;
    var first = center - Math.floor(slots / 2);
    return first + (((slot - first) % slots) + slots) % slots;
}

function widthOf(index, layout) {
    var near = nearness(index - layout.position);
    var lift = layout.hoverStrength * clamp(1 - Math.abs(index - layout.hoverPoint), 0, 1) * (1 - near);
    return (layout.slice + (layout.hero - layout.slice) * near) * (1 + hoverGain * lift);
}

function frames(layout) {
    var count = layout.count;
    if (count === 0 || layout.slots === 0)
        return [];
    var position = clamp(layout.position, 0, count - 1);
    var center = Math.round(position);
    var anchor = Math.min(Math.floor(position), count - 1);
    var fraction = position - anchor;
    var half = Math.floor(layout.slots / 2);
    var low = Math.max(0, Math.min(center - half, anchor) - 1);
    var high = Math.min(count - 1, Math.max(center + half, anchor + 1) + 1);

    var widths = {};
    var centers = {};
    var run = 0;
    for (var index = low; index <= high; index++) {
        widths[index] = widthOf(index, layout);
        centers[index] = run + widths[index] / 2;
        run += widths[index] + layout.gap;
    }
    var next = anchor + 1 <= high ? centers[anchor + 1] : centers[anchor];
    var shift = layout.viewWidth / 2 - (centers[anchor] + (next - centers[anchor]) * fraction);

    var result = [];
    for (var slot = 0; slot < layout.slots; slot++) {
        var shown = slotIndex(slot, center, layout.slots, count);
        if (shown < low || shown > high) {
            result.push({ index: shown, visible: false, left: 0, width: 0, height: 0, offset: 99, near: 0 });
            continue;
        }
        var near = nearness(shown - layout.position);
        result.push({
            index: shown,
            visible: true,
            left: centers[shown] - widths[shown] / 2 + shift,
            width: widths[shown],
            height: layout.sliceHeight + (layout.heroHeight - layout.sliceHeight) * near,
            offset: shown - layout.position,
            near: near
        });
    }
    return result;
}

function edgeFade(left, width, viewWidth, reach) {
    var middle = left + width / 2;
    return clamp(Math.min(middle, viewWidth - middle) / reach, 0, 1);
}
