import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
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
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        readonly property int b: ShellConfig.borderThickness
        readonly property int barW: ShellConfig.barWidth
        readonly property int r: ShellConfig.borderRounding
        readonly property int sideWidth: ShellConfig.moduleIsland ? Math.max(0, (win.width - win.barW - win.b) / 2 - 200) : win.width - win.barW
        readonly property color frameColor: Theme.surface

        mask: Region {
            Region { x: win.barW; y: 0; width: win.sideWidth; height: win.b }
            Region { x: win.width - win.sideWidth; y: 0; width: win.sideWidth; height: win.b }
            Region { x: win.barW; y: win.height - win.b; width: win.width - win.barW; height: win.b }
            Region { x: win.width - win.b; y: 0; width: win.b; height: win.height }
            Region { x: win.barW; y: win.b; width: win.r; height: win.r }
            Region { x: win.width - win.b - win.r; y: win.b; width: win.r; height: win.r }
            Region { x: win.barW; y: win.height - win.b - win.r; width: win.r; height: win.r }
            Region { x: win.width - win.b - win.r; y: win.height - win.b - win.r; width: win.r; height: win.r }
        }

        Rectangle {
            x: win.barW; y: 0
            width: win.width - win.barW
            height: win.b
            color: win.frameColor
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }
        Rectangle {
            x: win.barW; y: win.height - win.b
            width: win.width - win.barW
            height: win.b
            color: win.frameColor
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }
        Rectangle {
            x: win.width - win.b; y: win.b
            width: win.b
            height: win.height - 2 * win.b
            color: win.frameColor
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }

        ConcaveCorner {
            x: win.barW; y: win.b
            size: win.r
            fillColor: win.frameColor
            corner: "br"
        }
        ConcaveCorner {
            x: win.width - win.b - win.r; y: win.b
            size: win.r
            fillColor: win.frameColor
            corner: "bl"
        }
        ConcaveCorner {
            x: win.barW; y: win.height - win.b - win.r
            size: win.r
            fillColor: win.frameColor
            corner: "tr"
        }
        ConcaveCorner {
            x: win.width - win.b - win.r; y: win.height - win.b - win.r
            size: win.r
            fillColor: win.frameColor
            corner: "tl"
        }

        FrameGlow {
            x: win.barW
            y: win.b
            width: win.width - win.barW - win.b
            height: win.height - 2 * win.b
            radius: win.r
        }
    }
}
