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
    property string projectId: ""
    property var profiles: []
    property string current: ""
    readonly property int minutesLeft: -1
    readonly property string consoleUrl: "https://console.cloud.google.com/home/dashboard?project=" + projectId

    function refresh() {
        listProc.running = true;
    }

    function activate(name) {
        activateProc.command = ["bash", "-c",
            "gcloud config configurations activate \"$1\" && " +
            "mkdir -p \"$HOME/.cache/quickshell\" && " +
            "touch \"$HOME/.cache/quickshell/cloud-context.sh\" && " +
            "grep -v '^export CLOUDSDK_ACTIVE_CONFIG_NAME=' \"$HOME/.cache/quickshell/cloud-context.sh\" > \"$HOME/.cache/quickshell/cloud-context.sh.tmp\" || true; " +
            "mv \"$HOME/.cache/quickshell/cloud-context.sh.tmp\" \"$HOME/.cache/quickshell/cloud-context.sh\"; " +
            "echo \"export CLOUDSDK_ACTIVE_CONFIG_NAME=\\\"$1\\\"\" >> \"$HOME/.cache/quickshell/cloud-context.sh\"",
            "_", name];
        activateProc.running = true;
    }

    function openTerminal() {
        openProc.command = ["foot", "-e", "env", "CLOUDSDK_ACTIVE_CONFIG_NAME=" + root.current, "zsh"];
        openProc.running = true;
    }

    function openConsole() {
        consoleProc.command = ["firefox", "--new-window", root.consoleUrl];
        consoleProc.running = true;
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
                        var core = (active.properties && active.properties.core) ? active.properties.core : {};
                        root.account = core.account || "";
                        root.projectId = core.project || "";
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
    Process { id: consoleProc }
    Process { id: renewProc; onExited: root.refresh() }

    Timer {
        interval: 300000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
