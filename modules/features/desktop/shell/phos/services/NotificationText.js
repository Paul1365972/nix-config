.pragma library

var codeWords = /code|2fa|verif|bestätig|einmal|kennwort|passwor[dt]|one[- ]time/gi;
var codeAcronyms = /\b(PIN|TAN|OTP)\b/g;
var codeDigits = /(^|[^\w.,:\/])(\d{3}[ -]\d{3}|\d{4,8})(?![\w]|[.,:\/-]\d)/g;
var bareLink = /https?:\/\/[^\s<>"']*[^\s<>"'.,;:!?)]/g;
var markup = /(<a\b[^>]*>[\s\S]*?<\/a>|<[^>]+>)/i;
var openable = /^(https?|mailto):/i;
var reach = 30;

function plain(text) {
    return String(text || "").replace(/<[^>]+>/g, " ");
}

function spans(pattern, text, group) {
    const found = [];
    pattern.lastIndex = 0;
    for (let match = pattern.exec(text); match !== null; match = pattern.exec(text)) {
        const value = match[group];
        const end = match.index + match[0].length;
        found.push({ value: value, start: end - value.length, end: end });
    }
    return found;
}

function oneTimeCode(summary, body) {
    const heading = plain(summary) + "\n";
    const text = heading + plain(body);
    const words = spans(codeWords, text, 0).concat(spans(codeAcronyms, text, 0));
    let best = null;
    for (const candidate of spans(codeDigits, text, 2)) {
        for (const word of words) {
            const announced = word.end <= heading.length && candidate.start >= heading.length;
            const distance = Math.max(0, candidate.start - (announced ? heading.length : word.end), word.start - candidate.end);
            if (distance <= reach && (best === null || distance < best.distance))
                best = { distance: distance, code: candidate.value };
        }
    }
    return best === null ? "" : best.code.replace(/[ -]/g, "");
}

function linked(body) {
    return String(body || "").split(markup).map(function (part, index) {
        return index % 2 === 1 ? part : part.replace(bareLink, '<a href="$&">$&</a>');
    }).join("");
}

function opens(link) {
    return openable.test(link);
}
