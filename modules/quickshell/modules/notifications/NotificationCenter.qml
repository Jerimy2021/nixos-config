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

        readonly property bool shown: UiState.notifCenterOpen
        readonly property int b: ShellConfig.borderThickness
        readonly property int total: NotifServer.history.length
        readonly property int urgent: NotifServer.itemsFor("Urgentes").length

        anchors {
            top: true
            right: true
            bottom: true
        }
        implicitWidth: ShellConfig.notifWidth + 40
        color: "transparent"
        visible: shown || hideDelay.running
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        onShownChanged: if (!shown) hideDelay.restart()

        Timer {
            id: hideDelay
            interval: Theme.durMed + 30
        }

        mask: Region { item: panel }

        EdgePanel {
            id: panel
            shown: win.shown
            rounding: ShellConfig.borderRounding
            width: ShellConfig.notifWidth - win.b
            x: win.width - win.b - width
            y: win.b + 60
            height: win.height - y - (win.b + pr + ShellConfig.borderRounding)

            Item {
                id: header
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                height: 36

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: "Notificaciones"
                        color: Theme.textPrimary
                        font.family: Theme.fontUI
                        font.pixelSize: 16
                        font.weight: Font.Medium
                    }

                    Text {
                        text: win.total === 0 ? "Nada pendiente" : win.total + (win.total === 1 ? " pendiente" : " pendientes") + (win.urgent > 0 ? " · " + win.urgent + (win.urgent === 1 ? " urgente" : " urgentes") : "")
                        color: Theme.textMuted
                        font.family: Theme.fontUI
                        font.pixelSize: 11
                    }
                }

                PillButton {
                    anchors.right: closeButton.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: 32
                    icon: NotifServer.dndEnabled ? "\u{e7f6}" : "\u{e7f4}"
                    label: "No molestar"
                    bg: NotifServer.dndEnabled ? Theme.activeAccent : Theme.surfaceHover
                    fg: NotifServer.dndEnabled ? Theme.surfaceElevated : Theme.textPrimary
                    onClicked: NotifServer.toggleDnd()
                }

                RoundButton {
                    id: closeButton
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 32
                    implicitHeight: 32
                    icon: "\u{e409}"
                    iconSize: 18
                    onClicked: UiState.closeAll()
                }
            }

            DndToggle {
                id: dnd
                anchors.left: header.left
                anchors.right: header.right
                anchors.top: header.bottom
                anchors.topMargin: 10
            }

            Flickable {
                id: scroll
                anchors.left: header.left
                anchors.right: header.right
                anchors.top: dnd.bottom
                anchors.topMargin: NotifServer.dndEnabled ? 10 : 2
                anchors.bottom: clearAll.top
                anchors.bottomMargin: 10
                contentHeight: groups.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                visible: win.total > 0

                Column {
                    id: groups
                    width: scroll.width
                    spacing: 8

                    Repeater {
                        model: NotifServer.categories

                        delegate: NotificationGroup {
                            required property string modelData
                            name: modelData
                            width: groups.width
                        }
                    }
                }
            }

            Column {
                anchors.centerIn: scroll
                visible: win.total === 0
                spacing: 8

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "\u{e877}"
                    color: Theme.activeAccent
                    font.family: Theme.fontIcons
                    font.pixelSize: 40
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Todo al día"
                    color: Theme.textMuted
                    font.family: Theme.fontUI
                    font.pixelSize: 12
                }
            }

            PillButton {
                id: clearAll
                anchors.left: header.left
                anchors.right: header.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 14
                implicitHeight: 36
                visible: win.total > 0
                icon: "\u{e0b8}"
                label: "Limpiar todo"
                fontSize: 12
                bg: Theme.surfaceHover
                onClicked: NotifServer.clearHistory()
            }
        }
    }
}
