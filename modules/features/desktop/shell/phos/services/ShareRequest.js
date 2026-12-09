.pragma library

// xdph lists outputs as `<name length>:<name>:<x>:<y>:<width>:<height>;` in logical pixels.
function outputsOf(list) {
    const outputs = [];
    let rest = list;
    while (rest !== "") {
        const colon = rest.indexOf(":");
        const length = Number(rest.slice(0, colon));
        if (colon < 1 || !Number.isInteger(length))
            break;
        const name = rest.substr(colon + 1, length);
        rest = rest.slice(colon + 1 + length);
        const end = rest.indexOf(";");
        if (!rest.startsWith(":") || end < 0)
            break;
        const [x, y, width, height] = rest.slice(1, end).split(":").map(Number);
        outputs.push({ name: name, x: x, y: y, width: width, height: height });
        rest = rest.slice(end + 1);
    }
    return outputs;
}

// xdph lists windows as `<id>[HC>]<class>[HT>]<title>[HE>]<Hyprland address in decimal>[HA>]`.
function windowsOf(list) {
    return list.split("[HA>]")
        .map(entry => /^(\d+)\[HC>\]([\s\S]*)\[HT>\]([\s\S]*)\[HE>\](\d*)$/.exec(entry))
        .filter(match => match !== null)
        .map(match => ({ id: match[1], application: match[2], title: match[3], address: Number(match[4]) }));
}

function screen(output) {
    return `screen:${output}`;
}

function window(id) {
    return `window:${id}`;
}

function region(area) {
    return `region:${area.output}@${area.x},${area.y},${area.width},${area.height}`;
}

function answer(choice, remember) {
    return `[SELECTION]${remember ? "r" : ""}/${choice}`;
}
