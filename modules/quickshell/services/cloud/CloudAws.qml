pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string kind: "aws"
    readonly property string label: "AWS"
    property string status: "unknown"
    property string account: ""
    property var profiles: []
    property string current: ""
    readonly property int minutesLeft: -1
    readonly property bool isTemporary: current === "temp-terraform-bootstrap"
    readonly property string consoleUrl: account.length > 0
        ? "https://" + account + ".signin.aws.amazon.com/console"
        : "https://console.aws.amazon.com/"

    function parseProfiles(text) {
        var names = [];
        var lines = text.split("\n");
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim();
            var match = line.match(/^\[\s*(profile\s+)?([^\]]+)\s*\]$/);
            if (match) names.push(match[2].trim());
        }
        return names;
    }

    function refresh() {
        configFile.reload();
    }

    function checkStatus() {
        if (!root.current) return;
        statusProc.command = ["aws", "sts", "get-caller-identity", "--profile", root.current, "--output", "json"];
        statusProc.running = true;
    }

    function activate(name) {
        root.current = name;
        root.checkStatus();
        contextProc.command = ["bash", "-c",
            "mkdir -p \"$HOME/.cache/quickshell\" && " +
            "touch \"$HOME/.cache/quickshell/cloud-context.sh\" && " +
            "grep -v '^export AWS_PROFILE=' \"$HOME/.cache/quickshell/cloud-context.sh\" > \"$HOME/.cache/quickshell/cloud-context.sh.tmp\" || true; " +
            "mv \"$HOME/.cache/quickshell/cloud-context.sh.tmp\" \"$HOME/.cache/quickshell/cloud-context.sh\"; " +
            "echo \"export AWS_PROFILE=\\\"$1\\\"\" >> \"$HOME/.cache/quickshell/cloud-context.sh\"",
            "_", name];
        contextProc.running = true;
    }

    function openTerminal() {
        openProc.command = ["foot", "-e", "env", "AWS_PROFILE=" + root.current, "zsh"];
        openProc.running = true;
    }

    function openConsole() {
        consoleProc.command = ["firefox", "--new-window", root.consoleUrl];
        consoleProc.running = true;
    }

    function renew() {
        renewProc.command = ["foot", "-e", "aws", "configure", "--profile", root.current];
        renewProc.running = true;
    }

    FileView {
        id: configFile
        path: "/home/jerimy/.aws/config"
        onLoaded: {
            var names = root.parseProfiles(text());
            root.profiles = names;
            if (!root.current || names.indexOf(root.current) === -1) {
                root.current = names.indexOf("default") !== -1 ? "default" : (names.length > 0 ? names[0] : "");
            }
            root.checkStatus();
        }
        onLoadFailed: {
            root.profiles = [];
            root.status = "unknown";
        }
    }

    Process {
        id: statusProc
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var identity = JSON.parse(text);
                    root.account = identity.Account || "";
                } catch (e) {
                }
            }
        }
        onExited: (exitCode, exitStatus) => {
            root.status = exitCode === 0 ? "active" : "expired";
        }
    }

    Process { id: openProc }
    Process { id: consoleProc }
    Process { id: contextProc }
    Process { id: renewProc; onExited: root.checkStatus() }

    Timer {
        interval: 300000
        running: true
        repeat: true
        onTriggered: root.checkStatus()
    }

    Component.onCompleted: refresh()
}
