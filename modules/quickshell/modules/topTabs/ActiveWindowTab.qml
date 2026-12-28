import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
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
        }
        implicitHeight: ShellConfig.borderThickness + 30
        visible: ShellConfig.moduleActiveWindow
        color: "transparent"
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        readonly property int b: ShellConfig.borderThickness
        readonly property int barW: ShellConfig.barWidth
        readonly property int pr: Math.min(ShellConfig.borderRounding, 22)
        readonly property string appClass: Hypr.activeClient ? Hypr.activeClient.class : ""
        readonly property string appLabel: appClass.length > 0 ? appClass : "Escritorio"
        readonly property bool hasIcon: appClass.length > 0 && Quickshell.hasThemeIcon(appClass)

        Rectangle {
            id: card
            anchors.top: parent.top
            anchors.topMargin: win.b
            x: Math.round(win.barW + (win.width - win.barW - win.b - width) / 2)
            width: row.implicitWidth + 36
            height: 30
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: win.pr
            bottomRightRadius: win.pr
            color: Theme.surface
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
            opacity: UiState.agendaOpen ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

            MouseArea {
                id: tabArea
                anchors.fill: parent
                hoverEnabled: true
                enabled: ShellConfig.moduleAgenda
                cursorShape: Qt.PointingHandCursor
                onClicked: UiState.toggleAgenda()
            }

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 8

                IconImage {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 16
                    visible: win.hasIcon
                    source: win.hasIcon ? Quickshell.iconPath(win.appClass) : ""
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !win.hasIcon
                    text: "\u{e30c}"
                    font.family: Theme.fontIcons
                    font.pixelSize: 16
                    color: Theme.activeAccent
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: win.appLabel
                    font.family: Theme.fontUI
                    font.pixelSize: 12
                    color: Theme.textPrimary
                }
            }
        }

        ConcaveCorner {
            x: card.x - win.pr
            y: win.b
            size: win.pr
            fillColor: Theme.surface
            opacity: card.opacity
            corner: "bl"
        }
        ConcaveCorner {
            x: card.x + card.width
            y: win.b
            size: win.pr
            fillColor: Theme.surface
            opacity: card.opacity
            corner: "br"
        }

        mask: Region {
            Region { x: card.x; y: win.b; width: card.width; height: card.height }
            Region { x: card.x - win.pr; y: win.b; width: win.pr; height: win.pr }
            Region { x: card.x + card.width; y: win.b; width: win.pr; height: win.pr }
        }
    }
}
