.pragma library

var idle = 0;
var ordinary = 1;
var urgent = 2;
var essential = 3;

function importance(isIdle, module) {
    return isIdle ? idle : module.essential === true ? essential : module.urgent === true ? urgent : ordinary;
}

function width(candidates) {
    return candidates.reduce((total, candidate) => total + candidate.width, 0);
}

function dropped(candidates, budget, chevronWidth) {
    let used = width(candidates);
    if (used <= budget)
        return [];
    used += chevronWidth;
    const leastImportantFirst = [idle, ordinary, urgent, essential]
        .reduce((order, level) => order.concat(candidates.filter(candidate => candidate.importance === level)), []);
    const gone = [];
    for (const candidate of leastImportantFirst) {
        if (used <= budget)
            break;
        used -= candidate.width;
        gone.push(candidate.id);
    }
    return gone;
}
