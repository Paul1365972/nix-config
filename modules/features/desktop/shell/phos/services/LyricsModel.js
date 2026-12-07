.pragma library

var origin = "https://lrclib.net/api";
var agent = "desktop-lyrics-widget/1.0";
var durationTolerance = 3;

function query(track) {
    const fields = { track_name: track.title, artist_name: track.artist, album_name: track.album, duration: track.duration > 0 ? Math.round(track.duration) : "" };
    return Object.keys(fields).filter(name => fields[name] !== "").map(name => `${name}=${encodeURIComponent(fields[name])}`).join("&");
}

function record(entry) {
    return {
        synced: typeof entry.syncedLyrics === "string" ? entry.syncedLyrics : "",
        plain: typeof entry.plainLyrics === "string" ? entry.plainLyrics : "",
        instrumental: entry.instrumental === true
    };
}

function best(results, duration) {
    const gap = entry => duration > 0 ? Math.abs(entry.duration - duration) : 0;
    const candidates = (Array.isArray(results) ? results : []).map(entry => Object.assign(record(entry), { gap: gap(entry) }));
    const useful = candidates.filter(entry => entry.synced !== "" || entry.plain !== "" || entry.instrumental).sort((left, right) => left.gap - right.gap);
    const timed = useful.find(entry => entry.synced !== "" && entry.gap <= durationTolerance);
    const chosen = timed || useful[0] || { synced: "", plain: "", instrumental: false };
    return { synced: chosen === timed ? chosen.synced : "", plain: chosen.plain, instrumental: chosen.instrumental };
}

function timed(text) {
    const found = [];
    for (const row of text.split("\n")) {
        const stamp = /\[(\d+):(\d+(?:\.\d+)?)\]/g;
        const words = row.replace(stamp, "").trim();
        for (let match = stamp.exec(row); match !== null; match = stamp.exec(row))
            found.push({ time: Number(match[1]) * 60 + Number(match[2]), text: words });
    }
    return found.sort((left, right) => left.time - right.time);
}

function spread(text, length) {
    const rows = text.split("\n").map(row => row.trim()).filter(row => row !== "");
    const pace = length > 0 ? length * 0.9 / rows.length : 4;
    return rows.map((row, index) => ({ time: length * 0.05 + index * pace, text: row }));
}

function lines(given, length) {
    if (!given)
        return [];
    return given.synced !== "" ? timed(given.synced) : spread(given.plain, length);
}

function indexAt(rows, position) {
    let low = 0;
    let high = rows.length;
    while (low < high) {
        const middle = (low + high) >> 1;
        if (rows[middle].time <= position)
            low = middle + 1;
        else
            high = middle;
    }
    return low - 1;
}
