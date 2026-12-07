.pragma library

function clock(seconds) {
    const whole = Math.max(0, Math.floor(seconds));
    const pad = value => String(value).padStart(2, "0");
    const hours = Math.floor(whole / 3600);
    const minutes = Math.floor(whole / 60) % 60;
    return (hours > 0 ? hours + ":" + pad(minutes) : minutes) + ":" + pad(whole % 60);
}
