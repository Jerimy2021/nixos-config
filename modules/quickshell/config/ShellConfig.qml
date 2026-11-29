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
