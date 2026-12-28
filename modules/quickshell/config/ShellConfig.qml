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
