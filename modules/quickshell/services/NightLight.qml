pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property bool scheduled: false
    property bool active: false

    function inSchedule() {
        var hour = new Date().getHours();
        var from = ShellConfig.nightFrom;
        var to = ShellConfig.nightTo;
        return from > to ? hour >= from || hour < to : hour >= from && hour < to;
    }

    function check() {
        var scheduled = root.inSchedule();
        if (scheduled === root.scheduled) return;
        root.scheduled = scheduled;
        root.active = scheduled;
    }

    function toggle() {
        root.active = !root.active;
    }

    Component.onCompleted: root.check()

    Process {
        command: ["wlsunset", "-S", "06:00", "-s", "18:00", "-t", ShellConfig.nightTemperature, "-T", ShellConfig.nightTemperature + 1]
        running: root.active
        onExited: if (root.active) root.active = false
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.check()
    }
}
