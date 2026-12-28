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

        readonly property bool shown: NotifServer.toastShown && !UiState.notifCenterOpen
        readonly property var toast: NotifServer.toast
        readonly property var actions: toast ? NotifServer.visibleActions(toast.source) : []
        readonly property int b: ShellConfig.borderThickness

        anchors {
            top: true
            right: true
        }
        implicitWidth: ShellConfig.toastWidth + 20
        implicitHeight: panel.y + panel.height + panel.pr
        color: "transparent"
        visible: shown || hideDelay.running
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        onShownChanged: if (!shown) hideDelay.restart()

        Timer {
            id: hideDelay
            interval: Theme.durMed + 30
        }

        mask: Region { item: panel }

        EdgePanel {
            id: panel
            shown: win.shown
            width: ShellConfig.toastWidth - win.b
            height: content.implicitHeight + 28
            x: win.width - win.b - width
            y: win.b + 30 + pr + 8

            HoverHandler {
                onHoveredChanged: NotifServer.toastHovered = hovered
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: UiState.toggleNotifCenter()
            }

            Column {
                id: content
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14
                spacing: 10

                Row {
                    width: parent.width
                    spacing: 12

                    Rectangle {
                        id: badge
                        width: 38
                        height: 38
                        radius: 12
                        color: Theme.surfaceHover

                        Text {
                            anchors.centerIn: parent
                            text: win.toast ? win.toast.style.icon : ""
                            color: win.toast ? win.toast.style.color : Theme.textPrimary
                            font.family: Theme.fontIcons
                            font.pixelSize: 20
                        }
                    }

                    Column {
                        width: parent.width - badge.width - parent.spacing
                        spacing: 2

                        Text {
                            width: parent.width
                            text: win.toast ? win.toast.app + " · ahora" : ""
                            textFormat: Text.PlainText
                            color: Theme.textMuted
                            font.family: Theme.fontUI
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            text: win.toast ? win.toast.title : ""
                            textFormat: Text.PlainText
                            color: win.toast && win.toast.sticky ? Theme.danger : Theme.textPrimary
                            font.family: Theme.fontUI
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            visible: text.length > 0
                            text: win.toast ? win.toast.body : ""
                            textFormat: Text.StyledText
                            color: Theme.textMuted
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }
                    }
                }

                Row {
                    x: 50
                    spacing: 6

                    Repeater {
                        model: win.actions

                        delegate: PillButton {
                            required property var modelData
                            required property int index
                            implicitHeight: 30
                            fontSize: 12
                            label: modelData.text
                            bg: index === 0 ? Theme.activeAccent : Theme.surfaceHover
                            fg: index === 0 ? Theme.surfaceElevated : Theme.textPrimary
                            onClicked: {
                                modelData.invoke();
                                NotifServer.hideToast();
                            }
                        }
                    }

                    PillButton {
                        implicitHeight: 30
                        fontSize: 12
                        label: "Ocultar"
                        bg: Theme.surfaceHover
                        onClicked: NotifServer.hideToast()
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 3
                    radius: 2
                    visible: win.toast ? !win.toast.sticky : false
                    color: Theme.surfaceHover

                    Rectangle {
                        width: parent.width * NotifServer.toastProgress
                        height: parent.height
                        radius: parent.radius
                        color: Theme.activeAccent
                    }
                }
            }
        }
    }
}
