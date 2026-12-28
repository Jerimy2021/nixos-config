pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string configPath: "/home/jerimy/.config/quickshell/config/shell-config.json"

    property int borderThickness: 10
    property int borderRounding: 25
    property int barWidth: 48
    property var barEntries: ["Logo", "Workspaces", "Clock", "Tray", "StatusIcons", "Power"]
    property int popoutRounding: 22
    property int moduleGap: 10
    property bool moduleActiveWindow: true
    property bool moduleTray: true
    property bool moduleCloud: true
    property bool moduleSsh: true
    property bool modulePolkit: true
    property int polkitWidth: 380
    property real polkitDim: 0.45
    property int notifWidth: 390
    property int toastWidth: 360
    property int toastTimeout: 6000
    property bool notifHandle: true
    property int launcherWidth: 600
    property int launcherRows: 6
    property bool moduleAgenda: true
    property int agendaWidth: 520
    property int agendaRows: 5
    property int agendaRefresh: 10
    property int agendaReminder: 10
    property bool weatherAuto: true
    property string weatherPlace: ""
    property real weatherLatitude: 0
    property real weatherLongitude: 0
    property int nightFrom: 19
    property int nightTo: 9
    property int nightTemperature: 4000

    function applyFrom(json) {
        if (json.border) {
            if (json.border.thickness !== undefined) root.borderThickness = json.border.thickness;
            if (json.border.rounding !== undefined) root.borderRounding = json.border.rounding;
        }
        if (json.bar) {
            if (json.bar.width !== undefined) root.barWidth = json.bar.width;
            if (json.bar.entries !== undefined) root.barEntries = json.bar.entries;
        }
        if (json.popouts && json.popouts.rounding !== undefined) {
            root.popoutRounding = json.popouts.rounding;
        }
        if (json.moduleGap !== undefined) root.moduleGap = json.moduleGap;
        if (json.modules) {
            if (json.modules.activeWindow !== undefined) root.moduleActiveWindow = json.modules.activeWindow;
            if (json.modules.tray !== undefined) root.moduleTray = json.modules.tray;
            if (json.modules.cloud !== undefined) root.moduleCloud = json.modules.cloud;
            if (json.modules.ssh !== undefined) root.moduleSsh = json.modules.ssh;
            if (json.modules.polkit !== undefined) root.modulePolkit = json.modules.polkit;
            if (json.modules.agenda !== undefined) root.moduleAgenda = json.modules.agenda;
        }
        if (json.notifications) {
            if (json.notifications.width !== undefined) root.notifWidth = json.notifications.width;
            if (json.notifications.toastWidth !== undefined) root.toastWidth = json.notifications.toastWidth;
            if (json.notifications.toastTimeout !== undefined) root.toastTimeout = json.notifications.toastTimeout;
            if (json.notifications.handle !== undefined) root.notifHandle = json.notifications.handle;
        }
        if (json.launcher) {
            if (json.launcher.width !== undefined) root.launcherWidth = json.launcher.width;
            if (json.launcher.rows !== undefined) root.launcherRows = json.launcher.rows;
        }
        if (json.agenda) {
            if (json.agenda.width !== undefined) root.agendaWidth = json.agenda.width;
            if (json.agenda.rows !== undefined) root.agendaRows = json.agenda.rows;
            if (json.agenda.refresh !== undefined) root.agendaRefresh = Math.max(1, json.agenda.refresh);
            if (json.agenda.reminder !== undefined) root.agendaReminder = json.agenda.reminder;
        }
        if (json.weather) {
            if (json.weather.auto !== undefined) root.weatherAuto = json.weather.auto;
            if (json.weather.latitude !== undefined) root.weatherLatitude = json.weather.latitude;
            if (json.weather.longitude !== undefined) root.weatherLongitude = json.weather.longitude;
            if (json.weather.place !== undefined) root.weatherPlace = json.weather.place;
        }
        if (json.nightLight) {
            if (json.nightLight.from !== undefined) root.nightFrom = json.nightLight.from;
            if (json.nightLight.to !== undefined) root.nightTo = json.nightLight.to;
            if (json.nightLight.temperature !== undefined) root.nightTemperature = json.nightLight.temperature;
        }
        if (json.polkit) {
            if (json.polkit.width !== undefined) root.polkitWidth = json.polkit.width;
            if (json.polkit.dim !== undefined) root.polkitDim = json.polkit.dim;
        }
    }

    FileView {
        id: file
        path: root.configPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.applyFrom(JSON.parse(text()));
            } catch (e) {
            }
        }
        onLoadFailed: {}
    }
}
