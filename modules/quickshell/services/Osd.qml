pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root

    property string kind: ""
    property bool shown: false
    property real brightness: 0
    property string noticeIcon: ""
    property string noticeText: ""
    property bool noticeOn: true

    readonly property bool hasLevel: kind === "volume" || kind === "brightness"
    readonly property bool on: {
        if (kind === "volume") return !Volume.muted;
        if (kind === "mic") return !Volume.sourceMuted;
        return kind === "brightness" || noticeOn;
    }
    readonly property real level: kind === "volume" ? Volume.volume : brightness
    readonly property string icon: {
        if (kind === "volume") {
            if (Volume.muted) return "\u{e04f}";
            return Volume.volume < 0.5 ? "\u{e04d}" : "\u{e050}";
        }
        if (kind === "mic") return Volume.sourceMuted ? "\u{e02b}" : "\u{e31d}";
        if (kind === "brightness") return "\u{e3ab}";
        return noticeIcon;
    }
    readonly property string text: {
        if (kind === "volume") return Volume.muted ? "Silencio" : Math.round(Volume.volume * 100) + " %";
        if (kind === "mic") return Volume.sourceMuted ? "Micrófono apagado" : "Micrófono encendido";
        if (kind === "brightness") return Math.round(brightness * 100) + " %";
        return noticeText;
    }

    function show(name) {
        root.kind = name;
        root.shown = true;
        hide.restart();
    }

    function notice(icon, text, on) {
        root.noticeIcon = icon;
        root.noticeText = text;
        root.noticeOn = on;
        root.show("notice");
    }

    function handle(name) {
        if (name === "volume" || name === "mic") root.show(name);
        else if (name === "brightness") {
            if (!brightnessDelay.running) brightnessDelay.start();
        } else if (name === "wlan" || name === "bluetooth") {
            radio.name = name;
            radioDelay.restart();
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "custom" && event.data.startsWith("osd ")) root.handle(event.data.slice(4));
        }
    }

    Timer {
        id: hide
        interval: 1500
        onTriggered: root.shown = false
    }

    Timer {
        id: brightnessDelay
        interval: 60
        onTriggered: brightnessProc.running = true
    }

    Process {
        id: brightnessProc
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                var parts = text.trim().split("\n")[0].split(",");
                if (parts.length < 4) return;
                root.brightness = parseInt(parts[3]) / 100;
                root.show("brightness");
            }
        }
    }

    Timer {
        id: radioDelay
        interval: 500
        onTriggered: radio.running = true
    }

    Process {
        id: radio
        property string name: ""
        command: ["rfkill", "--noheadings", "--output", "TYPE,SOFT,HARD"]
        stdout: StdioCollector {
            onStreamFinished: {
                var radios = text.split("\n").map(line => line.trim().split(/\s+/)).filter(parts => parts[0] === radio.name);
                if (radios.length === 0) return;
                var on = radios.every(parts => parts[1] === "unblocked" && parts[2] === "unblocked");
                if (radio.name === "wlan") {
                    root.notice(on ? "\u{e63e}" : "\u{e648}", on ? "Wi-Fi encendido" : "Wi-Fi apagado", on);
                    Network.refresh();
                } else {
                    root.notice(on ? "\u{e1a7}" : "\u{e1a9}", on ? "Bluetooth encendido" : "Bluetooth apagado", on);
                }
            }
        }
    }
}
