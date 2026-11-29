import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

Variants {
    model: Quickshell.screens

    Item {
        id: root
        required property var modelData

        Exclusion {
            screen: root.modelData
            edge: "left"
            exclusiveZone: ShellConfig.barWidth
        }
        Exclusion {
            screen: root.modelData
            edge: "top"
            exclusiveZone: ShellConfig.borderThickness
        }
        Exclusion {
            screen: root.modelData
            edge: "right"
            exclusiveZone: ShellConfig.borderThickness
        }
        Exclusion {
            screen: root.modelData
            edge: "bottom"
            exclusiveZone: ShellConfig.borderThickness
        }

        component Exclusion: PanelWindow {
            required property string edge

            anchors {
                left: edge === "left"
                top: edge === "top"
                right: edge === "right"
                bottom: edge === "bottom"
            }
            implicitWidth: 1
            implicitHeight: 1
            color: "transparent"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        }
    }
}
