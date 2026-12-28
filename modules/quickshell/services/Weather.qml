pragma Singleton
import QtQuick
import Quickshell
import qs.config

Singleton {
    id: root

    property bool available: false
    property int temperature: 0
    property int code: 0
    property bool daytime: true

    readonly property string icon: {
        if (code <= 1) return daytime ? "\u{e81a}" : "\u{ef44}";
        if (code === 2) return daytime ? "\u{f172}" : "\u{f174}";
        if (code === 3) return "\u{f15c}";
        if (code <= 48) return "\u{e818}";
        if (code >= 95) return "\u{ebdb}";
        if ((code >= 71 && code <= 77) || code === 85 || code === 86) return "\u{e2cd}";
        return "\u{f176}";
    }

    function refresh() {
        var request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE || request.status !== 200) return;
            var current = JSON.parse(request.responseText).current;
            root.temperature = Math.round(current.temperature_2m);
            root.code = current.weather_code;
            root.daytime = current.is_day === 1;
            root.available = true;
        };
        request.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + ShellConfig.weatherLatitude
            + "&longitude=" + ShellConfig.weatherLongitude + "&current=temperature_2m,weather_code,is_day");
        request.send();
    }

    Timer {
        interval: root.available ? 1800000 : 120000
        running: ShellConfig.moduleAgenda && ShellConfig.weatherPlace.length > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
