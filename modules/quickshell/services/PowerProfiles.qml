pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var profiles: ["power-saver", "balanced", "performance"]
    property string current: ""
    property bool available: false

    function refresh() {
        getProc.running = false;
        getProc.running = true;
    }

    function set(profile) {
        setProc.command = ["powerprofilesctl", "set", profile];
        setProc.running = true;
    }

    Process {
        id: getProc
        command: ["powerprofilesctl", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                var value = text.trim();
                if (value.length > 0) {
                    root.current = value;
                    root.available = true;
                } else {
                    root.available = false;
                }
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) root.available = false;
        }
    }

    Process {
        id: setProc
        onExited: root.refresh()
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
