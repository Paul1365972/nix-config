import QtQuick
import qs.services

LauncherProvider {
    id: root

    readonly property var offer: asked ? Timers.parse(term) : null
    readonly property string wanted: term.toLowerCase()

    results: {
        if (!asked)
            return [];
        const starting = offer === null ? [] : [{
            title: `Start a ${Timers.spoken(offer.seconds)} timer`,
            detail: offer.name || "Notifies when the time is up",
            icon: "timer",
            tag: "Timer",
            rank: 130,
            offer: offer
        }];
        return starting.concat(Timers.timers
            .filter(timer => "timers".startsWith(wanted) || timer.label.toLowerCase().includes(wanted))
            .map(timer => ({
                title: `${timer.label} · ${timer.remainingText}`,
                detail: `${timer.paused ? "Paused, Enter resumes" : "Enter pauses"} · Shift+Enter cancels`,
                icon: timer.paused ? "pause_circle" : "timer",
                tag: "Timer",
                rank: 120,
                timer: timer.id
            })));
    }

    function activate(result: var, alternate: bool): void {
        if (result.offer)
            Timers.start(result.offer.seconds, result.offer.name);
        else if (alternate)
            Timers.cancel(result.timer);
        else
            Timers.toggle(result.timer);
    }
}
