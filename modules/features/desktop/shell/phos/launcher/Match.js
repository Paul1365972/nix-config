.pragma library

function subsequence(text, pattern) {
    let position = 0;
    for (const character of pattern) {
        position = text.indexOf(character, position);
        if (position < 0)
            return false;
        position++;
    }
    return true;
}

function score(pattern, name, extra) {
    const wanted = pattern.toLowerCase();
    const title = name.toLowerCase();
    if (wanted === "")
        return 1;
    if (title.startsWith(wanted))
        return 100;
    if (title.split(/[\s\-_.:]+/).some(word => word.startsWith(wanted)))
        return 80;
    if (title.includes(wanted))
        return 60;
    if ((extra || "").toLowerCase().includes(wanted))
        return 35;
    return subsequence(title, wanted) ? 20 : 0;
}
