import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property var monitor: Hyprland.monitorFor(modelData)
        readonly property bool shown: Osd.shown && (Quickshell.screens.length === 1 || (monitor !== null && monitor === Hyprland.focusedMonitor))
        readonly property color tone: Osd.on ? Theme.activeAccent : Theme.textMuted

        anchors.bottom: true
        margins.bottom: 46
        implicitWidth: 340
        implicitHeight: 64
        color: "transparent"
        visible: shown || pill.opacity > 0
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}

        Rectangle {
            id: pill
            anchors.horizontalCenter: parent.horizontalCenter
            y: win.shown ? 6 : 18
            width: row.implicitWidth + 40
            height: 52
            radius: height / 2
            color: Theme.surfaceElevated
            border.width: 1
            border.color: Theme.withAlpha(win.tone, 0.35)
            opacity: win.shown ? 1 : 0

            Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
            Behavior on opacity { NumberAnimation { duration: win.shown ? Theme.durFast : Theme.durMed } }
            Behavior on width { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 14

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Osd.icon
                    color: win.tone
                    font.family: Theme.fontIcons
                    font.pixelSize: 24
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Osd.hasLevel
                    width: 170
                    height: 8
                    radius: 4
                    color: Theme.surfaceBorder

                    Rectangle {
                        height: parent.height
                        radius: 4
                        width: parent.width * Math.max(0, Math.min(1, Osd.level))
                        color: win.tone
                        Behavior on width { NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeOutCubic } }
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Osd.hasLevel ? 62 : implicitWidth
                    text: Osd.text
                    color: Theme.textPrimary
                    font.family: Theme.fontUI
                    font.pixelSize: 15
                    font.weight: Font.Medium
                }
            }
        }
    }
}
