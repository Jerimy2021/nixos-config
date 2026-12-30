import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            top: true
            right: true
            bottom: true
        }
        implicitWidth: ShellConfig.toastWidth + 40
        color: "transparent"
        visible: NotifServer.toasts.length > 0
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: NotifServer.urgentToast ? WlrLayer.Overlay : WlrLayer.Top

        mask: Region { item: stack }

        Column {
            id: stack
            x: win.width - ShellConfig.borderThickness - width
            y: ShellConfig.borderThickness + 60
            spacing: 26

            move: Transition {
                NumberAnimation { property: "y"; duration: Theme.durSlow; easing.type: Theme.easeOutCubic }
            }

            Repeater {
                model: ScriptModel {
                    values: NotifServer.toasts
                    objectProp: "key"
                }

                delegate: NotificationToast {
                    required property var modelData
                    toast: modelData
                }
            }
        }
    }
}
