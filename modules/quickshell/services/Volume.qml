pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    readonly property real volume: (sink && sink.audio) ? sink.audio.volume : 0
    readonly property bool muted: (sink && sink.audio) ? sink.audio.muted : false
    readonly property bool sourceMuted: (source && source.audio) ? source.audio.muted : false

    function toggleSinkMuted() {
        if (sink && sink.audio) sink.audio.muted = !sink.audio.muted;
    }

    function toggleSourceMuted() {
        if (source && source.audio) source.audio.muted = !source.audio.muted;
    }

    property list<var> playbackNodes: []
    property list<var> captureNodes: []

    function refreshNodes() {
        var pb = [];
        var cap = [];
        var values = Pipewire.nodes.values;
        for (var i = 0; i < values.length; i++) {
            var node = values[i];
            if (node.isStream || !node.audio) continue;
            if (node.isSink) pb.push(node); else cap.push(node);
        }
        root.playbackNodes = pb;
        root.captureNodes = cap;
    }

    function setVolume(node, v) {
        if (!node || !node.audio) return;
        node.audio.muted = false;
        node.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleMute(node) {
        if (!node || !node.audio) return;
        node.audio.muted = !node.audio.muted;
    }

    function nodeLabel(node) {
        if (!node) return "?";
        return node.description || node.name || "Dispositivo";
    }

    function isDisplay(node) {
        return /hdmi|displayport/i.test((node.name || "") + " " + (node.description || ""));
    }

    function shortName(node) {
        if (!node) return "?";
        if (root.isDisplay(node)) return "TV o monitor";
        if (/^bluez/.test(node.name)) return node.description || "Bluetooth";
        if (/^alsa_(output|input)\.pci/.test(node.name)) return "Laptop";
        return node.description || node.name;
    }

    function nodeIcon(node) {
        if (root.isDisplay(node)) return "\u{e333}";
        if (/^bluez/.test(node.name)) return "\u{e310}";
        return "\u{e31e}";
    }

    function useSink(node) {
        Pipewire.preferredDefaultAudioSink = node;
        Osd.notice(root.nodeIcon(node), "Sonido: " + root.shortName(node), true);
    }

    function useSource(node) {
        Pipewire.preferredDefaultAudioSource = node;
    }

    Component.onCompleted: refreshNodes()

    Connections {
        target: Pipewire.nodes
        function onValuesChanged() { root.refreshNodes(); }
    }

    PwObjectTracker {
        objects: [root.sink, root.source].concat(root.playbackNodes, root.captureNodes).filter(function (n) { return !!n; })
    }
}
