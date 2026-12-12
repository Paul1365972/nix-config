pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    readonly property bool online: Networking.connectivity === NetworkConnectivity.Full

    property int readers: 0
    property var pending: null
    property var payload: null
    property date fetchedAt: new Date()
    readonly property var current: payload?.current_condition?.[0] ?? null
    readonly property var forecast: payload?.weather ?? []
    readonly property var area: payload?.nearest_area?.[0] ?? null

    readonly property bool ready: current !== null
    readonly property real temperature: Number(current?.temp_C ?? 0)
    readonly property int feelsLike: Math.round(Number(current?.FeelsLikeC ?? temperature))
    readonly property int high: Math.round(Number(forecast[0]?.maxtempC ?? temperature))
    readonly property int low: Math.round(Number(forecast[0]?.mintempC ?? temperature))
    readonly property int humidity: Number(current?.humidity ?? 0)
    readonly property int windKmph: Number(current?.windspeedKmph ?? 0)
    readonly property int windDegree: Number(current?.winddirDegree ?? 0)
    readonly property int uvIndex: Number(current?.uvIndex ?? 0)
    readonly property int pressure: Number(current?.pressure ?? 0)
    readonly property int visibility: Number(current?.visibility ?? 0)
    readonly property string locationName: {
        const city = area?.areaName?.[0]?.value ?? "";
        const country = area?.country?.[0]?.value ?? "";
        return [city, country].filter(Boolean).join(", ");
    }
    readonly property string updatedAt: ready ? Qt.formatTime(fetchedAt, "HH:mm") : ""
    readonly property string condition: (current?.weatherDesc?.[0]?.value ?? "").trim()
    readonly property string icon: ready ? weatherIcon(Number(current.weatherCode), isNight(fetchedAt.getHours())) : "partly_cloudy_day"
    readonly property var hourly: {
        const firstHour = fetchedAt.getHours() - 2;
        const upcoming = [];
        forecast.slice(0, 2).forEach((day, dayIndex) => {
            (day.hourly ?? []).forEach(slot => {
                const hour = Math.floor(Number(slot.time ?? 0) / 100);
                if (hour + dayIndex * 24 >= firstHour)
                    upcoming.push({
                        time: `${String(hour).padStart(2, "0")}:00`,
                        temp: Math.round(Number(slot.tempC ?? 0)),
                        icon: weatherIcon(Number(slot.weatherCode ?? 116), isNight(hour)),
                        rain: precipitationChance(slot)
                    });
            });
        });
        return upcoming.slice(0, 6);
    }
    readonly property var days: forecast.slice(0, 3).map((day, index) => {
        const slots = day.hourly ?? [];
        const midday = slots[Math.floor(slots.length / 2)] ?? null;
        const dateParts = String(day.date ?? "").split("-").map(Number);
        return {
            label: index === 0 ? "Today" : new Date(dateParts[0], dateParts[1] - 1, dateParts[2]).toLocaleDateString(Qt.locale(), "ddd"),
            min: Math.round(Number(day.mintempC ?? 0)),
            max: Math.round(Number(day.maxtempC ?? 0)),
            rain: slots.reduce((highest, slot) => Math.max(highest, precipitationChance(slot)), 0),
            icon: weatherIcon(Number(midday?.weatherCode ?? 116), false),
            condition: (midday?.weatherDesc?.[0]?.value ?? "").trim()
        };
    })

    function isNight(hour: int): bool {
        return hour >= 21 || hour < 6;
    }

    function precipitationChance(slot: var): int {
        return Math.max(Number(slot.chanceofrain ?? 0), Number(slot.chanceofsnow ?? 0));
    }

    function weatherIcon(code: int, night: bool): string {
        if (code === 113) return night ? "clear_night" : "clear_day";
        if (code === 116) return night ? "partly_cloudy_night" : "partly_cloudy_day";
        if (code === 119 || code === 122) return "cloud";
        if (code === 143 || code === 248 || code === 260) return "foggy";
        if (code === 200 || code >= 386) return "thunderstorm";
        if ([179, 182, 185, 227, 230, 281, 284, 350].includes(code) || (code >= 311 && code <= 338) || (code >= 362 && code <= 377))
            return "weather_snowy";
        return "rainy";
    }

    function refresh(): void {
        if (pending)
            return;
        const request = new XMLHttpRequest();
        pending = request;
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE)
                return;
            root.pending = null;
            if (request.status !== 200)
                return;
            try {
                const parsed = JSON.parse(request.responseText);
                root.fetchedAt = new Date();
                root.payload = parsed;
            } catch (error) {
                console.warn(`weather: unreadable response: ${error}`);
            }
        };
        request.open("GET", `https://wttr.in/${encodeURIComponent(Settings.weatherLocation)}?format=j1`);
        request.send();
    }

    Timer {
        interval: 30 * 60 * 1000
        running: root.online && root.readers > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!root.ready || Date.now() - root.fetchedAt.getTime() >= interval)
                root.refresh();
        }
    }
}
