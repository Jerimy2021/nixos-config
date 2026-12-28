pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool active: false
    property bool busy: false
    property string address: ""
    property int sessions: 0

    function refresh() {
        statusProc.running = false;
        statusProc.running = true;
    }

    function toggle() {
        if (root.busy) return;
        root.busy = true;
        actionProc.command = ["ssh-control", root.active ? "stop" : "start"];
        actionProc.running = true;
    }

    Process {
        id: actionProc
        onExited: {
            root.busy = false;
            root.refresh();
        }
    }

    Process {
        id: statusProc
        command: ["ssh-control", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var data = JSON.parse(text);
                    root.active = !!data.active;
                    root.address = data.address || "";
                    root.sessions = data.sessions || 0;
                } catch (e) {
                }
            }
        }
    }

    Timer {
        interval: 5000
        running: UiState.networkMenuOpen
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
