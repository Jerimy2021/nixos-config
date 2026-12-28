pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool active: false

    function toggle() {
        root.active = !root.active;
    }

    Process {
        command: ["systemd-inhibit", "--what=idle", "--who=QuickShell", "--why=Cafeína", "sleep", "infinity"]
        running: root.active
        onExited: if (root.active) root.active = false
    }
}
