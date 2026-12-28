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

        anchors.right: true
        margins.right: ShellConfig.borderThickness
        implicitWidth: 22
        implicitHeight: 64
        color: "transparent"
        visible: ShellConfig.notifHandle && !UiState.notifCenterOpen
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        Rectangle {
            anchors.fill: parent
            topLeftRadius: 12
            bottomLeftRadius: 12
            color: Theme.surface

            Text {
                id: bell
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 2
                text: NotifServer.dndEnabled ? "\u{e7f6}" : "\u{e7f4}"
                color: area.containsMouse ? Theme.activeAccent : Theme.textMuted
                font.family: Theme.fontIcons
                font.pixelSize: 16

                Behavior on color { ColorAnimation { duration: Theme.durFast } }
            }

            Rectangle {
                anchors.right: bell.right
                anchors.top: bell.top
                anchors.margins: -2
                width: 7
                height: 7
                radius: 4
                visible: NotifServer.history.length > 0
                color: Theme.danger
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: UiState.toggleNotifCenter()
            }
        }
    }
}
