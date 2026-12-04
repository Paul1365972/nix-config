pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool ready: false
    property real temperature: 0
    property real feelsLike: 0
    property string condition: ""
    property string icon: "partly_cloudy_day"
    property string place: ""
    property var forecast: []

    readonly property var icons: ({
            "113": "clear_day",
            "116": "partly_cloudy_day",
            "119": "cloud",
            "122": "cloud",
            "143": "foggy",
            "248": "foggy",
            "260": "foggy",
            "176": "rainy",
            "263": "rainy",
            "266": "rainy",
            "293": "rainy",
            "296": "rainy",
            "299": "rainy",
            "302": "rainy",
            "305": "rainy",
            "308": "rainy",
            "353": "rainy",
            "356": "rainy",
            "359": "rainy",
            "179": "weather_snowy",
            "227": "weather_snowy",
            "230": "weather_snowy",
            "323": "weather_snowy",
            "326": "weather_snowy",
            "329": "weather_snowy",
            "332": "weather_snowy",
            "335": "weather_snowy",
            "338": "weather_snowy",
            "368": "weather_snowy",
            "371": "weather_snowy",
            "200": "thunderstorm",
            "386": "thunderstorm",
            "389": "thunderstorm"
        })

    function refresh(): void {
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE || request.status !== 200)
                return;
            try {
                const data = JSON.parse(request.responseText);
                const now = data.current_condition[0];
                const condition = now.weatherDesc[0].value;
                const forecast = data.weather.slice(0, 3).map(day => ({
                            date: day.date,
                            high: parseFloat(day.maxtempC),
                            low: parseFloat(day.mintempC),
                            icon: root.icons[day.hourly[4].weatherCode] ?? "partly_cloudy_day"
                        }));
                root.temperature = parseFloat(now.temp_C);
                root.feelsLike = parseFloat(now.FeelsLikeC);
                root.condition = condition;
                root.icon = root.icons[now.weatherCode] ?? "partly_cloudy_day";
                root.place = data.nearest_area?.[0]?.areaName?.[0]?.value ?? "";
                root.forecast = forecast;
                root.ready = true;
            } catch (error) {}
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
