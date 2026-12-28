pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property bool available: false
    property int temperature: 0
    property int code: 0
    property bool daytime: true
    property bool ready: false
    property bool manual: false
    property bool notFound: false
    property string place: ""
    property real latitude: 0
    property real longitude: 0
    property double updated: 0

    readonly property bool enabled: ShellConfig.moduleAgenda && ShellConfig.weatherPlace.length > 0
    readonly property bool watching: UiState.agendaOpen

    signal placed

    readonly property string icon: {
        if (code <= 1) return daytime ? "\u{e81a}" : "\u{ef44}";
        if (code === 2) return daytime ? "\u{f172}" : "\u{f174}";
        if (code === 3) return "\u{f15c}";
        if (code <= 48) return "\u{e818}";
        if (code >= 95) return "\u{ebdb}";
        if ((code >= 71 && code <= 77) || code === 85 || code === 86) return "\u{e2cd}";
        return "\u{f176}";
    }

    onWatchingChanged: {
        root.notFound = false;
        if (watching && root.enabled && root.ready && Date.now() - root.updated > 300000) root.refresh();
    }

    function request(url, done) {
        var http = new XMLHttpRequest();
        http.onreadystatechange = () => {
            if (http.readyState !== XMLHttpRequest.DONE) return;
            var data = null;
            try {
                if (http.status === 200) data = JSON.parse(http.responseText);
            } catch (e) {
            }
            done(data);
        };
        http.open("GET", url);
        http.send();
    }

    function setPlace(name, latitude, longitude, manual) {
        root.place = name;
        root.latitude = latitude;
        root.longitude = longitude;
        root.manual = manual;
        stateFile.setText(JSON.stringify({ place: name, latitude: latitude, longitude: longitude, manual: manual }));
    }

    function refresh() {
        if (root.manual || !ShellConfig.weatherAuto) {
            root.fetch();
            return;
        }
        root.request("https://get.geojs.io/v1/ip/geo.json", data => {
            if (root.manual) return;
            var latitude = data ? parseFloat(data.latitude) : NaN;
            var longitude = data ? parseFloat(data.longitude) : NaN;
            if (data && data.city && !isNaN(latitude) && !isNaN(longitude)) {
                root.setPlace(data.city, latitude, longitude, false);
            }
            root.fetch();
        });
    }

    function fetch() {
        var known = root.place.length > 0;
        var place = known ? root.place : ShellConfig.weatherPlace;
        var latitude = known ? root.latitude : ShellConfig.weatherLatitude;
        var longitude = known ? root.longitude : ShellConfig.weatherLongitude;
        root.request("https://api.open-meteo.com/v1/forecast?latitude=" + latitude.toFixed(2) + "&longitude=" + longitude.toFixed(2)
            + "&current=temperature_2m,weather_code,is_day", data => {
            if (!data || !data.current) return;
            if (known && root.place !== place) return;
            root.place = place;
            root.latitude = latitude;
            root.longitude = longitude;
            root.temperature = Math.round(data.current.temperature_2m);
            root.code = data.current.weather_code;
            root.daytime = data.current.is_day === 1;
            root.updated = Date.now();
            root.available = true;
        });
    }

    function search(text) {
        var name = text.trim();
        root.notFound = false;
        if (name.length === 0) {
            root.manual = false;
            root.refresh();
            root.placed();
            return;
        }
        root.request("https://geocoding-api.open-meteo.com/v1/search?count=1&language=es&name=" + encodeURIComponent(name), data => {
            var hit = data && data.results ? data.results[0] : null;
            if (!hit) {
                root.notFound = true;
                return;
            }
            root.setPlace(hit.name, hit.latitude, hit.longitude, true);
            root.fetch();
            root.placed();
        });
    }

    FileView {
        id: stateFile
        path: Quickshell.statePath("weather.json")
        printErrors: false
        onLoaded: {
            try {
                var saved = JSON.parse(text());
                root.place = saved.place;
                root.latitude = saved.latitude;
                root.longitude = saved.longitude;
                root.manual = saved.manual;
            } catch (e) {
            }
            root.ready = true;
        }
        onLoadFailed: root.ready = true
    }

    Timer {
        interval: root.available ? 1800000 : 120000
        running: root.enabled && root.ready
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
