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
    property list<var> toasts: []
    property int toastSerial: 0
    property int unread: 0
    property bool dndEnabled: false
    property int dndDuration: 0
    property double now: Date.now()

    readonly property var categories: ["Urgentes", "Mensajes", "Sistema"]
    readonly property var systemApps: ["sistema", "agenda", "grimblast", "grim", "networkmanager", "network", "nm-applet", "blueman", "bluetooth", "udiskie", "hyprland", "nixos", "spotify", "power"]
    readonly property bool hasUrgent: root.history.some(n => root.categoryOf(n) === "Urgentes")
    readonly property bool urgentToast: root.toasts.some(t => t.sticky)

    signal arrived
    signal toastClosed(int key)

    function categoryOf(n) {
        if (n && n.urgency === NotificationUrgency.Critical) return "Urgentes";
        return root.systemApps.indexOf(root.appLabel(n).toLowerCase()) === -1 ? "Mensajes" : "Sistema";
    }

    function categoryStyle(name) {
        if (name === "Urgentes") return { icon: "\u{e645}", color: Theme.danger };
        if (name === "Mensajes") return { icon: "\u{e0b7}", color: Theme.googleChat };
        return { icon: "\u{e8b8}", color: Theme.textPrimary };
    }

    function interrupts(n) {
        return root.categoryOf(n) !== "Sistema" || n.transient || n.appName === "Agenda" || root.visibleActions(n).length > 0;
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
        return root.history.filter(n => root.categoryOf(n) === name);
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
        root.unread = Math.min(root.unread, root.history.length);
        root.toasts.filter(t => t.source === n).forEach(t => root.toastClosed(t.key));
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
        var toast = {
            key: root.toastSerial,
            source: n,
            app: name,
            style: root.appStyle(name),
            title: n.summary,
            body: root.cleanBody(n),
            sticky: n.urgency === NotificationUrgency.Critical
        };
        root.toastSerial = root.toastSerial + 1;
        var sticky = root.toasts.filter(t => t.sticky);
        var passing = root.toasts.filter(t => !t.sticky);
        var next = toast.sticky ? [toast].concat(sticky, passing) : sticky.concat([toast], passing);
        root.toasts = next.slice(0, 4);
        next.slice(4).forEach(t => root.expire(t));
    }

    function closeToast(key) {
        root.toastClosed(key);
    }

    function closeToasts() {
        root.toasts.forEach(t => root.toastClosed(t.key));
    }

    function attend(key) {
        var toast = root.toasts.find(t => t.key === key);
        if (toast && root.history.indexOf(toast.source) !== -1) toast.source.dismiss();
        else root.toastClosed(key);
    }

    function dropToast(key) {
        var toast = root.toasts.find(t => t.key === key);
        root.toasts = root.toasts.filter(t => t.key !== key);
        if (toast) root.expire(toast);
    }

    function expire(toast) {
        if (toast.source && toast.source.transient) toast.source.expire();
    }

    function enableDnd(durationMs) {
        dndTimer.stop();
        root.dndEnabled = true;
        root.dndDuration = durationMs;
        root.closeToasts();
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

    Connections {
        target: UiState
        function onNotifCenterOpenChanged() {
            if (!UiState.notifCenterOpen) return;
            root.closeToasts();
            root.unread = 0;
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

                if (!notification.lastGeneration && !UiState.notifCenterOpen) {
                    root.unread = root.unread + 1;
                    root.arrived();
                }
            }

            if (!silent && root.interrupts(notification)) root.showToast(notification);
        }
    }
}
