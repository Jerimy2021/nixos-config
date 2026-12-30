import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }
        color: "transparent"
        exclusiveZone: 0
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        mask: Region {}

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: ShellConfig.barWidth
            anchors.topMargin: ShellConfig.borderThickness
            anchors.rightMargin: ShellConfig.borderThickness
            anchors.bottomMargin: ShellConfig.borderThickness
            radius: ShellConfig.borderRounding
            color: "transparent"
            border.width: 2
            border.color: Theme.withAlpha(Theme.activeAccent, 0.45)
        }
    }
}
