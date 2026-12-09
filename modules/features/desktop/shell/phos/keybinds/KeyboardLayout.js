.pragma library

var modifiers = [
    { mask: 64, name: "SUPER", label: "Super", accented: true },
    { mask: 4, name: "CTRL", label: "Ctrl" },
    { mask: 8, name: "ALT", label: "Alt" },
    { mask: 1, name: "SHIFT", label: "Shift" }
];
var modifierMask = 77;
var unit = 15;

function key(code, name, label, width, extra) {
    return Object.assign({ code: code, name: name, label: label, width: width || 1, aliases: [], modifier: 0, icon: "" }, extra || {});
}

function letters(text, firstCode) {
    return text.split("").map((letter, index) => key(firstCode + index, letter, letter.toUpperCase()));
}

var rows = [
    [
        key(9, "escape", "Esc", 1.5),
        key(67, "f1", "F1", 1, { aliases: ["xf86audiomute"] }),
        key(68, "f2", "F2", 1, { aliases: ["xf86audiolowervolume"] }),
        key(69, "f3", "F3", 1, { aliases: ["xf86audioraisevolume"] }),
        key(70, "f4", "F4", 1, { aliases: ["xf86audioprev"] }),
        key(71, "f5", "F5", 1, { aliases: ["xf86audioplay", "xf86audiopause"] }),
        key(72, "f6", "F6", 1, { aliases: ["xf86audionext"] }),
        key(73, "f7", "F7", 1, { aliases: ["xf86monbrightnessdown"] }),
        key(74, "f8", "F8", 1, { aliases: ["xf86monbrightnessup"] }),
        key(75, "f9", "F9"),
        key(76, "f10", "F10"),
        key(95, "f11", "F11", 1, { aliases: ["print"] }),
        key(96, "f12", "F12"),
        key(119, "delete", "Del", 1.5)
    ],
    [key(49, "grave", "`")].concat(letters("1234567890", 10), [key(20, "minus", "-"), key(21, "equal", "="), key(22, "backspace", "", 2, { icon: "backspace" })]),
    [key(23, "tab", "Tab", 1.5)].concat(letters("qwertyuiop", 24), [key(34, "bracketleft", "["), key(35, "bracketright", "]"), key(51, "backslash", "\\", 1.5)]),
    [key(66, "caps_lock", "Caps", 1.75)].concat(letters("asdfghjkl", 38), [key(47, "semicolon", ";"), key(48, "apostrophe", "'"), key(36, "return", "", 2.25, { icon: "keyboard_return" })]),
    [key(50, "shift_l", "Shift", 2.25, { modifier: 1 })].concat(letters("zxcvbnm", 52), [key(59, "comma", ","), key(60, "period", "."), key(61, "slash", "/"), key(62, "shift_r", "Shift", 2.75, { modifier: 1 })]),
    [
        key(37, "control_l", "Ctrl", 1.25, { modifier: 4 }),
        key(0, "", "Fn"),
        key(133, "super_l", "Super", 1.25, { modifier: 64 }),
        key(64, "alt_l", "Alt", 1.25, { modifier: 8 }),
        key(65, "space", "", 3.75),
        key(108, "alt_r", "Alt", 1.25, { modifier: 8 }),
        key(105, "control_r", "Ctrl", 1.25, { modifier: 4 }),
        key(113, "left", "", 1, { icon: "arrow_back" }),
        key(111, "up", "", 1, { icon: "arrow_upward" }),
        key(116, "down", "", 1, { icon: "arrow_downward" }),
        key(114, "right", "", 1, { icon: "arrow_forward" })
    ]
];

var keys = rows.reduce((all, row) => all.concat(row), []);

var legends = [
    { name: "space", label: "Space" },
    { name: "print", label: "Print" },
    { name: "mouse:272", label: "Drag", icon: "left_click" },
    { name: "mouse:273", label: "Drag", icon: "right_click" },
    { name: "mouse_down", label: "Scroll", icon: "mouse" },
    { name: "mouse_up", label: "Scroll", icon: "mouse" },
    { name: "xf86audioraisevolume", icon: "volume_up" },
    { name: "xf86audiolowervolume", icon: "volume_down" },
    { name: "xf86audiomute", icon: "volume_off" },
    { name: "xf86audiomicmute", icon: "mic_off" },
    { name: "xf86monbrightnessup", icon: "brightness_high" },
    { name: "xf86monbrightnessdown", icon: "brightness_low" },
    { name: "xf86audioplay", icon: "play_arrow" },
    { name: "xf86audiopause", icon: "pause" },
    { name: "xf86audioprev", icon: "skip_previous" },
    { name: "xf86audionext", icon: "skip_next" }
];

var mediaKeys = {
    VolumeUp: "XF86AudioRaiseVolume",
    VolumeDown: "XF86AudioLowerVolume",
    VolumeMute: "XF86AudioMute",
    MicMute: "XF86AudioMicMute",
    MonBrightnessUp: "XF86MonBrightnessUp",
    MonBrightnessDown: "XF86MonBrightnessDown",
    MediaPlay: "XF86AudioPlay",
    MediaPause: "XF86AudioPause",
    MediaTogglePlayPause: "XF86AudioPlay",
    MediaPrevious: "XF86AudioPrev",
    MediaNext: "XF86AudioNext",
    Print: "Print"
};

function canonicalKey(name) {
    return String(name).toLowerCase();
}

function keyAt(code) {
    return keys.find(candidate => candidate.code === code && candidate.code !== 0) || null;
}

function carries(drawn, name) {
    return drawn.name === name || drawn.aliases.indexOf(name) >= 0 || name === "code:" + drawn.code;
}

function cap(name) {
    const lowered = canonicalKey(name);
    const legend = legends.find(candidate => candidate.name === lowered);
    if (legend)
        return { label: legend.label || "", icons: legend.icon ? [legend.icon] : [] };
    const coded = /^code:(\d+)$/.exec(lowered);
    const drawn = coded ? keyAt(Number(coded[1])) : keys.find(candidate => candidate.name === lowered);
    if (drawn)
        return { label: drawn.label, icons: drawn.icon ? [drawn.icon] : [] };
    return { label: /^(.|f\d+)$/.test(lowered) ? lowered.toUpperCase() : name, icons: [] };
}

function held(mask) {
    return modifiers.filter(modifier => mask & modifier.mask);
}

function chord(mask, name) {
    return held(mask).map(modifier => modifier.name).concat([canonicalKey(name)]).join("+");
}

function written(mask, name) {
    const pressed = canonicalKey(name);
    return held(mask).map(modifier => modifier.name).concat([pressed.length === 1 ? pressed.toUpperCase() : pressed]).join(" + ");
}

function parsed(text) {
    let mask = 0;
    let name = "";
    for (const part of String(text).split("+").map(piece => piece.trim()).filter(Boolean)) {
        const modifier = modifiers.find(candidate => candidate.name === part.toUpperCase());
        if (modifier)
            mask |= modifier.mask;
        else
            name = part;
    }
    return { mask: mask, key: canonicalKey(name) };
}

function caps(mask, name) {
    return held(mask).map(modifier => ({ label: modifier.label, accented: Boolean(modifier.accented) })).concat([cap(name)]);
}
