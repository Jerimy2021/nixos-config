pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string kind: "gcp"
    readonly property string label: "GCP"
    property string status: "unknown"
    property string account: ""
    property var profiles: []
    property string current: ""
    readonly property int minutesLeft: -1

    function refresh() {
        listProc.running = true;
    }

    function activate(name) {
        activateProc.command = ["gcloud", "config", "configurations", "activate", name];
        activateProc.running = true;
    }

    function openTerminal() {
        openProc.command = ["foot", "-e", "env", "CLOUDSDK_ACTIVE_CONFIG_NAME=" + root.current, "zsh"];
        openProc.running = true;
    }

    function renew() {
        renewProc.command = ["foot", "-e", "gcloud", "auth", "login"];
        renewProc.running = true;
    }

    Process {
        id: listProc
        command: ["gcloud", "config", "configurations", "list", "--format=json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var configs = JSON.parse(text);
                    root.profiles = configs.map(c => c.name);
                    var active = configs.find(c => c.is_active);
                    if (active) {
                        root.current = active.name;
                        root.account = (active.properties && active.properties.core) ? (active.properties.core.account || "") : "";
                    }
                } catch (e) {
                    root.profiles = [];
                }
                tokenProc.running = true;
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) root.status = "unknown";
        }
    }

    Process {
        id: tokenProc
        command: ["gcloud", "auth", "print-access-token"]
        onExited: (exitCode, exitStatus) => {
            root.status = exitCode === 0 ? "active" : "expired";
        }
    }

    Process { id: activateProc; onExited: root.refresh() }
    Process { id: openProc }
    Process { id: renewProc; onExited: root.refresh() }

    Timer {
        interval: 300000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
