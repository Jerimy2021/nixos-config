import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property bool shown: UiState.wallpaperPickerOpen

        anchors {
            bottom: true
            left: true
            right: true
        }
        margins {
            bottom: 0
        }
        implicitHeight: 480
        color: "transparent"
        visible: shown || hideDelay.running
        exclusiveZone: 0
        WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        onShownChanged: if (!shown) hideDelay.restart()

        Timer {
            id: hideDelay
            interval: Theme.durMed + 30
        }

        MouseArea {
            anchors.fill: parent
            enabled: win.shown
            onClicked: UiState.closeAll()
        }

        Rectangle {
            id: card

            readonly property real pickerWidth: 560
            readonly property real targetHeight: Math.max(200, Math.min(480, contentCol.implicitHeight + 40))

            width: pickerWidth + 40
            height: win.shown ? targetHeight : 0
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            clip: true

            Behavior on height { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }

            radius: 22
            bottomLeftRadius: 0
            bottomRightRadius: 0
            color: Theme.tintSurface(Theme.surface, Theme.activeAccent, 0.6)

            opacity: win.shown ? 1 : 0

            Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Theme.withAlpha(Theme.activeAccent, 0.5)
                shadowBlur: 0.6
                shadowVerticalOffset: 0
                shadowHorizontalOffset: 0
            }

            MouseArea {
                anchors.fill: parent
            }

            Column {
                id: contentCol
                anchors.centerIn: parent
                spacing: 14

                Column {
                    width: card.pickerWidth
                    spacing: 2

                    Text {
                        text: "FONDOS DE PANTALLA"
                        color: Theme.textMuted
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                        font.bold: true
                    }

                    Text {
                        readonly property string activePath: WorkspaceSync.wallpaperFor(Hypr.activeId)
                        text: "Activo: " + activePath.substring(activePath.lastIndexOf("/") + 1)
                        color: Theme.activeAccent
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        font.bold: true

                        Behavior on color { ColorAnimation { duration: Theme.durSlow } }
                    }
                }

                WallpaperPicker {
                    width: card.pickerWidth
                }
            }
        }
    }
}
