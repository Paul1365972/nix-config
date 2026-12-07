.pragma library

function parse(stamp) {
    const time = Date.parse(String(stamp || "").replace(/\.\d+/, ""));
    return Number.isFinite(time) && time > 0 ? new Date(time) : null;
}

function ago(date, now) {
    if (!date)
        return "";
    const minutes = Math.max(0, Math.round((now - date) / 60000));
    if (minutes < 1)
        return "just now";
    if (minutes < 60)
        return minutes + " min ago";
    const hours = Math.round(minutes / 60);
    if (hours < 24)
        return hours + " h ago";
    const days = Math.round(hours / 24);
    return days < 60 ? days + " d ago" : Math.round(days / 30) + " mo ago";
}
