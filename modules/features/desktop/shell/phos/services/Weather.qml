pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property var current: null
    readonly property bool ready: current !== null
    readonly property real temperature: Number(current?.temp_C ?? 0)
    readonly property string condition: current?.weatherDesc[0].value ?? ""
    readonly property string icon: ready ? weatherIcon(Number(current.weatherCode)) : "partly_cloudy_day"

    function weatherIcon(code: int): string {
        if (code === 113) return "clear_day";
        if (code === 116) return "partly_cloudy_day";
        if (code === 119 || code === 122) return "cloud";
        if (code === 143 || code === 248 || code === 260) return "foggy";
        if (code === 200 || code >= 386) return "thunderstorm";
        if ([179, 182, 185, 227, 230, 281, 284, 350].includes(code) || (code >= 311 && code <= 338) || (code >= 362 && code <= 377))
            return "weather_snowy";
        return "rainy";
    }

    function refresh(): void {
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState === XMLHttpRequest.DONE && request.status === 200)
                root.current = JSON.parse(request.responseText).current_condition[0];
        };
        request.open("GET", `https://wttr.in/${encodeURIComponent(Settings.weatherLocation)}?format=j1`);
        request.send();
    }

    Timer {
        interval: (root.ready ? 30 : 1) * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
