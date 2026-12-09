.pragma library

function size(buffer) {
    var bytes = new Uint8Array(buffer || new ArrayBuffer(0));
    if (bytes.length < 30)
        return null;
    var big16 = at => (bytes[at] << 8) | bytes[at + 1];
    var little16 = at => bytes[at] | (bytes[at + 1] << 8);
    var little24 = at => bytes[at] | (bytes[at + 1] << 8) | (bytes[at + 2] << 16);
    var big32 = at => (bytes[at] * 16777216) + (bytes[at + 1] << 16) + (bytes[at + 2] << 8) + bytes[at + 3];
    var tag = at => String.fromCharCode(bytes[at], bytes[at + 1], bytes[at + 2], bytes[at + 3]);

    if (tag(12) === "IHDR")
        return { width: big32(16), height: big32(20) };
    if (tag(0) === "GIF8")
        return { width: little16(6), height: little16(8) };
    if (tag(0) === "RIFF" && tag(8) === "WEBP") {
        if (tag(12) === "VP8 ")
            return { width: little16(26) & 0x3fff, height: little16(28) & 0x3fff };
        if (tag(12) === "VP8L") {
            var bits = little24(21) + bytes[24] * 16777216;
            return { width: (bits & 0x3fff) + 1, height: (Math.floor(bits / 16384) & 0x3fff) + 1 };
        }
        if (tag(12) === "VP8X")
            return { width: little24(24) + 1, height: little24(27) + 1 };
        return null;
    }
    if (bytes[0] === 0xff && bytes[1] === 0xd8)
        return jpeg(bytes, big16);
    return null;
}

function jpeg(bytes, big16) {
    var at = 2;
    while (at + 9 < bytes.length) {
        if (bytes[at] !== 0xff) {
            at++;
            continue;
        }
        var marker = bytes[at + 1];
        if (marker === 0xff || marker === 0xd8 || (marker >= 0xd0 && marker <= 0xd7) || marker === 0x01) {
            at++;
            continue;
        }
        var frame = marker >= 0xc0 && marker <= 0xcf && marker !== 0xc4 && marker !== 0xc8 && marker !== 0xcc;
        if (frame)
            return { width: big16(at + 7), height: big16(at + 5) };
        at += 2 + big16(at + 2);
    }
    return null;
}
