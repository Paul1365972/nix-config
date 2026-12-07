.pragma library

var range = 12;
var step = 0.5;
var quality = 1.41;
var sampleRate = 48000;
var lowest = 20;
var highest = 20000;
var bands = [
    { frequency: 31.25, label: "31" },
    { frequency: 62.5, label: "62" },
    { frequency: 125, label: "125" },
    { frequency: 250, label: "250" },
    { frequency: 500, label: "500" },
    { frequency: 1000, label: "1k" },
    { frequency: 2000, label: "2k" },
    { frequency: 4000, label: "4k" },
    { frequency: 8000, label: "8k" },
    { frequency: 16000, label: "16k" }
];
var flat = bands.map(() => 0);
var presets = [
    { name: "Flat", gains: flat },
    { name: "Bass", gains: [6, 5, 4, 2, 0, 0, 0, 0, 0, 0] },
    { name: "Vocal", gains: [-2, -1, 0, 2, 4, 4, 3, 1, 0, -1] },
    { name: "Treble", gains: [0, 0, 0, 0, 0, 0, 1, 3, 5, 6] },
    { name: "Loudness", gains: [5, 4, 2, 0, -1, -1, 0, 2, 4, 5] },
    { name: "Warm", gains: [3, 3, 2, 1, 0, 0, -1, -2, -2, -3] }
];

function valid(gains) {
    return Array.isArray(gains) && gains.length === bands.length && gains.every(gain => Number.isFinite(gain));
}

function snapped(gain) {
    return Math.max(-range, Math.min(range, Math.round(gain / step) * step));
}

function same(left, right) {
    return left.every((gain, index) => gain === right[index]);
}

function position(frequency) {
    return Math.log(frequency / lowest) / Math.log(highest / lowest);
}

function frequencyAt(fraction) {
    return lowest * Math.pow(highest / lowest, fraction);
}

function peaking(frequency, gain) {
    const amplitude = Math.pow(10, gain / 40);
    const omega = 2 * Math.PI * frequency / sampleRate;
    const alpha = Math.sin(omega) / (2 * quality);
    const cosine = -2 * Math.cos(omega);
    return { b0: 1 + alpha * amplitude, b1: cosine, b2: 1 - alpha * amplitude, a0: 1 + alpha / amplitude, a1: cosine, a2: 1 - alpha / amplitude };
}

function decibels(filter, frequency) {
    const omega = 2 * Math.PI * frequency / sampleRate;
    const power = (c0, c1, c2) => Math.pow(c0 + c1 * Math.cos(omega) + c2 * Math.cos(2 * omega), 2) + Math.pow(c1 * Math.sin(omega) + c2 * Math.sin(2 * omega), 2);
    return 10 * Math.log10(power(filter.b0, filter.b1, filter.b2) / power(filter.a0, filter.a1, filter.a2));
}

function curve(gains, count) {
    const filters = bands.map((band, index) => peaking(band.frequency, gains[index]));
    return Array.from({ length: count }, (unused, index) => {
        const frequency = frequencyAt(index / (count - 1));
        return filters.reduce((sum, filter) => sum + decibels(filter, frequency), 0);
    });
}

function headroom(gains) {
    return Math.max(0, ...curve(gains, 96));
}

function params(gains) {
    const controls = [`"preamp:Mult" ${Math.pow(10, -headroom(gains) / 20).toFixed(4)}`];
    gains.forEach((gain, index) => controls.push(`"band_${index + 1}:Gain" ${gain.toFixed(2)}`));
    return `{ params = [ ${controls.join(" ")} ] }`;
}
