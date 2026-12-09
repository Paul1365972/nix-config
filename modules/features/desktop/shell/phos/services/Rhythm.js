.pragma library

var lanes = [
    { key: "kick", first: 0, last: 12, refractory: 0.14, spread: 1.5 },
    { key: "snare", first: 16, last: 38, refractory: 0.1, spread: 1.7 },
    { key: "hat", first: 46, last: 63, refractory: 0.07, spread: 1.9 }
];

var hitsKept = 4;
var attackSeconds = 0.008;
var releaseSeconds = 0.17;
var capHoldSeconds = 0.22;
var capGravity = 3.4;
var capBounce = 0.3;
var statsSeconds = 0.6;
var pulseSeconds = 0.16;
var energySeconds = 0.25;
var presenceRiseSeconds = 0.12;
var presenceFallSeconds = 1.1;
var comboGapSeconds = 1.6;

function create(bandCount) {
    var zeros = () => new Array(bandCount).fill(0);
    return {
        clock: 0,
        envelope: zeros(),
        caps: zeros(),
        capVelocity: zeros(),
        capHold: zeros(),
        previous: zeros(),
        lanes: lanes.map(() => ({ mean: 0, deviation: 0, flux: 0, last: -10, hits: [] })),
        hits: [],
        energy: 0,
        pulse: 0,
        presence: 0,
        tempo: 0,
        beatSeconds: 0,
        combo: 0
    };
}

function approach(current, target, seconds, deltaSeconds) {
    return current + (target - current) * (1 - Math.exp(-deltaSeconds / seconds));
}

function follow(state, levels, deltaSeconds) {
    var attack = 1 - Math.exp(-deltaSeconds / attackSeconds);
    var release = 1 - Math.exp(-deltaSeconds / releaseSeconds);
    var sum = 0;
    for (var band = 0; band < state.envelope.length; band++) {
        var target = levels[band] || 0;
        var level = state.envelope[band];
        level += (target - level) * (target > level ? attack : release);
        state.envelope[band] = level;
        sum += level;
        settleCap(state, band, level, deltaSeconds);
    }
    state.energy = approach(state.energy, Math.min(1, sum / state.envelope.length * 2.6), energySeconds, deltaSeconds);
}

function settleCap(state, band, level, deltaSeconds) {
    if (level >= state.caps[band]) {
        state.caps[band] = level;
        state.capVelocity[band] = 0;
        state.capHold[band] = capHoldSeconds;
        return;
    }
    if (state.capHold[band] > 0) {
        state.capHold[band] -= deltaSeconds;
        return;
    }
    state.capVelocity[band] += capGravity * deltaSeconds;
    var cap = state.caps[band] - state.capVelocity[band] * deltaSeconds;
    if (cap <= level) {
        var landing = state.capVelocity[band];
        cap = level;
        state.capVelocity[band] = landing > 0.35 ? -landing * capBounce : 0;
    }
    state.caps[band] = Math.min(1, cap);
}

function detect(state, levels, frameSeconds) {
    var adapt = 1 - Math.exp(-frameSeconds / statsSeconds);
    for (var index = 0; index < lanes.length; index++) {
        var lane = lanes[index];
        var memory = state.lanes[index];
        var rise = 0;
        for (var band = lane.first; band <= lane.last; band++)
            rise += Math.max(0, (levels[band] || 0) - state.previous[band]);
        var flux = rise / (lane.last - lane.first + 1);
        var threshold = memory.mean + lane.spread * memory.deviation + 0.01;
        var rising = flux >= memory.flux;
        if (flux > threshold && rising && state.clock - memory.last > lane.refractory)
            strike(state, index, Math.max(0.2, Math.min(1, (flux / threshold - 1) * 0.45 + 0.3)));
        memory.deviation += (Math.abs(flux - memory.mean) - memory.deviation) * adapt;
        memory.mean += (flux - memory.mean) * adapt;
        memory.flux = flux;
    }
    for (var copy = 0; copy < state.previous.length; copy++)
        state.previous[copy] = levels[copy] || 0;
}

function strike(state, laneIndex, strength) {
    var memory = state.lanes[laneIndex];
    var since = state.clock - memory.last;
    var hit = { time: state.clock, lane: laneIndex, strength: strength };
    memory.last = state.clock;
    memory.hits = memory.hits.concat([hit]).slice(-hitsKept);
    state.hits = state.hits.concat([hit]).slice(-hitsKept);
    if (lanes[laneIndex].key !== "kick")
        return;
    state.pulse = Math.max(state.pulse, strength);
    state.combo = since < comboGapSeconds ? state.combo + 1 : 1;
    if (since > 0.27 && since < 1.5) {
        state.beatSeconds = state.beatSeconds > 0 ? state.beatSeconds + (since - state.beatSeconds) * 0.25 : since;
        var tempo = 60 / state.beatSeconds;
        while (tempo < 70)
            tempo *= 2;
        while (tempo > 180)
            tempo /= 2;
        state.tempo = tempo;
    }
}

function step(state, levels, deltaSeconds, fresh, audible) {
    var delta = Math.min(0.1, Math.max(0, deltaSeconds));
    state.clock += delta;
    follow(state, levels, delta);
    if (fresh)
        detect(state, levels, Math.max(delta, 1 / 60));
    state.pulse *= Math.exp(-delta / pulseSeconds);
    state.presence = approach(state.presence, audible ? 1 : 0, audible ? presenceRiseSeconds : presenceFallSeconds, delta);
    if (state.clock - state.lanes[0].last > comboGapSeconds)
        state.combo = 0;
    if (!audible && state.presence < 0.02)
        state.tempo = 0;
}

function age(state, hit) {
    return hit ? state.clock - hit.time : 99;
}

function laneHits(state, laneIndex) {
    var hits = state.lanes[laneIndex].hits;
    var values = [];
    for (var slot = 0; slot < hitsKept; slot++) {
        var hit = hits[hits.length - 1 - slot];
        values.push(age(state, hit), hit ? hit.strength : 0, 0, 0);
    }
    return values;
}

function laneLevel(state, laneIndex) {
    var lane = lanes[laneIndex];
    var sum = 0;
    for (var band = lane.first; band <= lane.last; band++)
        sum += state.envelope[band];
    return sum / (lane.last - lane.first + 1);
}

function groove(seconds, bandCount) {
    var beat = seconds * 2;
    var kick = Math.exp(-(beat % 1) * 7);
    var snare = Math.floor(beat) % 2 === 1 ? Math.exp(-(beat % 1) * 9) : 0;
    var hat = Math.exp(-((beat * 2) % 1) * 14);
    var levels = [];
    for (var band = 0; band < bandCount; band++) {
        var position = band / (bandCount - 1);
        var body = 0.16 + 0.2 * Math.pow(Math.sin(position * 5.1 + seconds * 0.7), 2) * (1 - position * 0.6);
        var low = kick * 0.8 * Math.exp(-position * 14);
        var mid = snare * 0.6 * Math.exp(-Math.pow((position - 0.42) * 5, 2));
        var high = hat * 0.45 * Math.exp(-Math.pow((position - 0.86) * 7, 2));
        levels.push(Math.min(1, body * (1 - position * 0.5) + low + mid + high));
    }
    return levels;
}
