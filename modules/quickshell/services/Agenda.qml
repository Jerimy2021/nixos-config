pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property bool configured: false
    property bool loaded: false
    property string error: ""
    property var events: []
    property double now: Date.now()
    property double selectedDay: 0
    property var reminders: ({})
    property var notified: ({})

    readonly property var locale: Qt.locale("es_PE")
    readonly property double today: startOfDay(now)
    readonly property double day: selectedDay > 0 ? selectedDay : today
    readonly property bool isToday: day === today
    readonly property var dayEvents: eventsOn(day)
    readonly property bool watching: UiState.agendaOpen

    readonly property var nextEvent: {
        var timed = root.eventsOn(root.today).filter(e => !e.allDay && e.end > root.now);
        return timed.find(e => e.start > root.now - 600000) || timed[0] || null;
    }

    readonly property var week: {
        var first = new Date(root.today);
        first.setDate(first.getDate() - (first.getDay() + 6) % 7);
        var out = [];
        for (var i = 0; i < 7; i++) {
            var date = new Date(first.getFullYear(), first.getMonth(), first.getDate() + i);
            out.push({
                time: date.getTime(),
                name: ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"][date.getDay()],
                number: date.getDate(),
                busy: root.eventsOn(date.getTime()).length > 0
            });
        }
        return out;
    }

    readonly property string title: {
        var text = new Date(root.day).toLocaleDateString(root.locale, "dddd d 'de' MMMM");
        return text.charAt(0).toUpperCase() + text.slice(1);
    }

    readonly property string summary: {
        if (!root.configured) return root.loaded ? "Calendario sin conectar" : "Cargando…";
        if (root.error === "link") return "La dirección del calendario ya no funciona";
        var count = root.dayEvents.length;
        var text = count === 0 ? "Sin eventos" : count + (count === 1 ? " evento" : " eventos");
        if (root.isToday) text += " hoy";
        return root.error !== "" ? text + " · sin actualizar" : text;
    }

    onWatchingChanged: {
        if (!watching) return;
        root.now = Date.now();
        root.selectedDay = 0;
        root.refresh();
    }

    function startOfDay(ms) {
        var date = new Date(ms);
        return new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
    }

    function eventsOn(day) {
        var date = new Date(day);
        var next = new Date(date.getFullYear(), date.getMonth(), date.getDate() + 1).getTime();
        return root.events.filter(e => e.start < next && (e.end > day || e.start >= day));
    }

    function clock(ms) {
        return Qt.formatTime(new Date(ms), "HH:mm");
    }

    function placeOf(e) {
        if (e.place.length > 0) return e.place;
        if (e.meeting.length === 0) return "";
        if (e.meeting.indexOf("meet.google.com") !== -1) return "Google Meet";
        return e.meeting.indexOf("zoom.us") !== -1 ? "Zoom" : "Teams";
    }

    function describe(e) {
        var when = e.allDay ? "Todo el día" : root.clock(e.start) + " – " + root.clock(e.end);
        var place = !e.allDay && e.end <= root.now ? "terminado" : root.placeOf(e);
        return place.length > 0 ? when + " · " + place : when;
    }

    function countdown(e) {
        var minutes = Math.ceil((e.start - root.now) / 60000);
        if (minutes <= 0) return "Ahora · termina a las " + root.clock(e.end);
        if (minutes < 60) return "Siguiente · en " + minutes + " min";
        var rest = minutes % 60;
        return "Siguiente · en " + Math.floor(minutes / 60) + " h" + (rest > 0 ? " " + rest + " min" : "");
    }

    function reminderAt(e) {
        return root.reminders[e.id] || e.start - ShellConfig.agendaReminder * 60000;
    }

    function snooze(e) {
        var reminders = Object.assign({}, root.reminders);
        reminders[e.id] = Math.max(Date.now(), root.reminderAt(e)) + 600000;
        root.reminders = reminders;
        var notified = Object.assign({}, root.notified);
        delete notified[e.id];
        root.notified = notified;
    }

    function join(e) {
        Quickshell.execDetached(["xdg-open", e.meeting]);
        UiState.closeAll();
    }

    function connect() {
        Quickshell.execDetached(["foot", "-e", "agenda-control", "add"]);
        UiState.closeAll();
    }

    function refresh() {
        if (!fetchProc.running) fetchProc.running = true;
    }

    function plain(text) {
        return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    function remind(e) {
        var args = ["-a", "Agenda", "-i", "x-office-calendar"];
        if (e.meeting.length > 0) args = args.concat(["-A", "join=Unirse"]);
        args = args.concat(["--", e.title, root.plain(root.describe(e))]);
        Quickshell.execDetached(["bash", "-c", "url=$1; shift; [ \"$(notify-send \"$@\")\" = join ] && xdg-open \"$url\"", "agenda", e.meeting].concat(args));
    }

    function checkReminders() {
        if (ShellConfig.agendaReminder <= 0) return;
        root.events.forEach(e => {
            if (e.allDay || root.notified[e.id] || root.now < root.reminderAt(e) || root.now >= e.end) return;
            var copy = Object.assign({}, root.notified);
            copy[e.id] = true;
            root.notified = copy;
            root.remind(e);
        });
    }

    Process {
        id: fetchProc
        command: ["agenda-control", "fetch"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var data = JSON.parse(text);
                    root.configured = data.configured;
                    root.error = data.error;
                    root.events = data.events;
                } catch (e) {
                    root.error = "network";
                }
                root.loaded = true;
                root.checkReminders();
            }
        }
    }

    Timer {
        interval: 20000
        running: ShellConfig.moduleAgenda
        repeat: true
        onTriggered: {
            root.now = Date.now();
            root.checkReminders();
        }
    }

    Timer {
        interval: ShellConfig.agendaRefresh * 60000
        running: ShellConfig.moduleAgenda
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
