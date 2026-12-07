.pragma library

function width(candidates) {
    return candidates.reduce((total, candidate) => total + candidate.width, 0);
}

function dropped(candidates, budget, chevronWidth) {
    let used = width(candidates);
    if (used <= budget)
        return [];
    used += chevronWidth;
    const gone = [];
    for (const candidate of candidates.filter(entry => !entry.urgent).concat(candidates.filter(entry => entry.urgent))) {
        if (used <= budget)
            break;
        used -= candidate.width;
        gone.push(candidate.id);
    }
    return gone;
}
