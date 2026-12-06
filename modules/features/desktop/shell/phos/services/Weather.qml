pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property var payload: null
    readonly property var current: payload?.current_condition?.[0] ?? null
    readonly property var today: payload?.weather?.[0] ?? null
    readonly property var area: payload?.nearest_area?.[0] ?? null

    readonly property bool ready: current !== null
    readonly property real temperature: Number(current?.temp_C ?? 0)
    readonly property real feelsLike: Number(current?.FeelsLikeC ?? temperature)
    readonly property int humidity: Number(current?.humidity ?? 0)
    readonly property int windKmph: Number(current?.windspeedKmph ?? 0)
    readonly property string windDir: current?.winddir16Point ?? ""
    readonly property int uvIndex: Number(current?.uvIndex ?? 0)
    readonly property real tempMax: Number(today?.maxtempC ?? temperature)
    readonly property real tempMin: Number(today?.mintempC ?? temperature)
    readonly property string areaName: {
        const city = area?.areaName?.[0]?.value ?? "";
        const country = area?.country?.[0]?.value ?? "";
        return [city, country].filter(Boolean).join(", ");
    }
    readonly property string condition: current?.weatherDesc?.[0]?.value ?? ""
    readonly property string icon: ready ? weatherIcon(Number(current.weatherCode)) : "partly_cloudy_day"
    readonly property var hourly: (today?.hourly ?? []).slice(0, 6).map(slot => ({
        time: `${String(Math.floor(Number(slot.time ?? 0) / 100)).padStart(2, "0")}:00`,
        temp: Number(slot.tempC ?? 0),
        icon: weatherIcon(Number(slot.weatherCode ?? 116))
    }))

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
                root.payload = JSON.parse(request.responseText);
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
