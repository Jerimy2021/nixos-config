pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

Singleton {
    id: root

    property list<var> history: []
    property var arrivals: ({})
    property var collapsed: ({})
    property var toast: null
    property bool toastShown: false
    property bool toastHovered: false
    property real toastProgress: 1
    property bool dndEnabled: false
    property int dndDuration: 0
    property double now: Date.now()

    readonly property var groupNames: {
        var names = [];
        for (var i = 0; i < root.history.length; i++) {
            var name = root.appLabel(root.history[i]);
            if (names.indexOf(name) === -1) names.push(name);
        }
        return names;
    }

    function appLabel(n) {
        if (!n) return "Sistema";
        var hay = (n.appName + " " + n.summary + " " + n.body).toLowerCase();
        if (hay.indexOf("chat.google.com") !== -1 || hay.indexOf("google chat") !== -1) return "Google Chat";
        if (n.appName === "" || n.appName === "notify-send") return "Sistema";
        return n.appName;
    }

    function appStyle(name) {
        var key = name.toLowerCase();
        if (key === "google chat") return { icon: "\u{e0b7}", color: Theme.googleChat };
        if (key.indexOf("discord") !== -1) return { icon: "\u{e0bf}", color: Theme.discord };
        if (key.indexOf("spotify") !== -1) return { icon: "\u{e1b8}", color: Theme.spotify };
        if (key === "sistema") return { icon: "\u{eb3b}", color: Theme.activeAccent };
        return { icon: "\u{e7f4}", color: Theme.activeAccent };
    }

    function itemsFor(name) {
        return root.history.filter(n => root.appLabel(n) === name);
    }

    function cleanBody(n) {
        return n ? (n.body || "").replace(/<img[^>]*>/gi, "") : "";
    }

    function visibleActions(n) {
        if (!n || !n.actions) return [];
        return n.actions.filter(a => a.identifier !== "default" && a.text.length > 0).slice(0, 2);
    }

    function openDefault(n) {
        if (!n || !n.actions) return;
        for (var i = 0; i < n.actions.length; i++) {
            if (n.actions[i].identifier === "default") {
                n.actions[i].invoke();
                UiState.closeAll();
                return;
            }
        }
    }

    function age(n) {
        var at = n ? root.arrivals[n.id] : undefined;
        if (at === undefined) return "";
        var minutes = Math.floor((root.now - at) / 60000);
        if (minutes < 1) return "ahora";
        if (minutes < 60) return "hace " + minutes + " min";
        var hours = Math.floor(minutes / 60);
        if (hours < 24) return "hace " + hours + " h";
        return "hace " + Math.floor(hours / 24) + " d";
    }

    function toggleCollapsed(name) {
        var copy = Object.assign({}, root.collapsed);
        copy[name] = !copy[name];
        root.collapsed = copy;
    }

    function forget(n) {
        root.history = root.history.filter(x => x !== n);
        var copy = Object.assign({}, root.arrivals);
        delete copy[n.id];
        root.arrivals = copy;
        if (root.toast && root.toast.source === n) {
            root.toast = Object.assign({}, root.toast, { source: null });
            root.hideToast();
        }
    }

    function dismiss(n) {
        if (n) n.dismiss();
    }

    function clearGroup(name) {
        root.itemsFor(name).forEach(n => n.dismiss());
    }

    function clearHistory() {
        root.history.slice().forEach(n => n.dismiss());
    }

    function showToast(n) {
        var name = root.appLabel(n);
        root.toast = {
            source: n,
            app: name,
            style: root.appStyle(name),
            title: n.summary,
            body: root.cleanBody(n),
            sticky: n.urgency === NotificationUrgency.Critical
        };
        root.toastShown = true;
        root.toastProgress = 1;
        toastTimer.stop();
        if (!root.toast.sticky) toastTimer.start();
    }

    function hideToast() {
        toastTimer.stop();
        root.toastShown = false;
        root.toastHovered = false;
        var n = root.toast ? root.toast.source : null;
        if (n && n.transient) n.expire();
    }

    function enableDnd(durationMs) {
        dndTimer.stop();
        root.dndEnabled = true;
        root.dndDuration = durationMs;
        root.hideToast();
        if (durationMs > 0) {
            dndTimer.interval = durationMs;
            dndTimer.start();
        }
    }

    function disableDnd() {
        dndTimer.stop();
        root.dndEnabled = false;
    }

    function toggleDnd() {
        if (root.dndEnabled) root.disableDnd(); else root.enableDnd(0);
    }

    Timer {
        id: dndTimer
        onTriggered: root.dndEnabled = false
    }

    Timer {
        interval: 20000
        running: UiState.notifCenterOpen
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = Date.now()
    }

    NumberAnimation {
        id: toastTimer
        target: root
        property: "toastProgress"
        from: 1
        to: 0
        duration: ShellConfig.toastTimeout
        paused: running && root.toastHovered
        onFinished: root.hideToast()
    }

    Connections {
        target: UiState
        function onNotifCenterOpenChanged() {
            if (UiState.notifCenterOpen) root.hideToast();
        }
    }

    NotificationServer {
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true

        onNotification: notification => {
            var silent = root.dndEnabled || UiState.notifCenterOpen || notification.lastGeneration;
            if (notification.transient && silent) return;

            notification.tracked = true;
            notification.closed.connect(() => root.forget(notification));

            if (!notification.transient) {
                root.now = Date.now();
                var times = Object.assign({}, root.arrivals);
                times[notification.id] = root.now;
                root.arrivals = times;

                var copy = [notification].concat(root.history);
                root.history = copy.slice(0, 50);
                copy.slice(50).forEach(n => n.dismiss());
            }

            if (!silent) root.showToast(notification);
        }
    }
}
