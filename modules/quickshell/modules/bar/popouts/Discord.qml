import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.config

Variants {
    model: Quickshell.screens

    PopoutFrame {
        id: win
        screen: modelData
        shown: UiState.discordMenuOpen
        bottomMargin: 270
        cardWidth: 280

        readonly property var items: NotifServer.history.filter(n => n.appName === "Discord")

        Item {
            width: parent.width
            height: 24

            Text {
                text: "\u{e0bf}"
                color: Theme.discord
                font.family: Theme.fontIcons
                font.pixelSize: 18
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 26
                anchors.verticalCenter: parent.verticalCenter
                text: "Discord"
                color: Theme.textPrimary
                font.family: Theme.fontUI
                font.pixelSize: 13
                font.bold: true
            }

            Rectangle {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: win.items.length > 0
                width: countText.implicitWidth + 16
                height: 18
                radius: 9
                color: Theme.withAlpha(Theme.danger, 0.22)

                Text {
                    id: countText
                    anchors.centerIn: parent
                    text: win.items.length + " sin leer"
                    color: Theme.danger
                    font.family: Theme.fontUI
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }

        Text {
            visible: win.items.length === 0
            text: "Sin notificaciones"
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            font.italic: true
        }

        Flickable {
            width: parent.width
            height: Math.min(180, list.implicitHeight)
            contentHeight: list.implicitHeight
            clip: true
            visible: win.items.length > 0

            Column {
                id: list
                width: parent.width
                spacing: 6

                Repeater {
                    model: win.items

                    delegate: Rectangle {
                        required property var modelData

                        width: list.width
                        height: col.implicitHeight + 16
                        radius: 12
                        color: Theme.surfaceFaint

                        Column {
                            id: col
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.margins: 10
                            spacing: 2

                            Text {
                                width: parent.width
                                text: modelData.summary
                                elide: Text.ElideRight
                                color: Theme.textPrimary
                                font.family: Theme.fontUI
                                font.pixelSize: 12
                                font.bold: true
                            }

                            Text {
                                width: parent.width
                                text: modelData.body
                                elide: Text.ElideRight
                                color: Theme.textMuted
                                font.family: Theme.fontUI
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
        }

        Row {
            width: parent.width
            spacing: 6

            Rectangle {
                width: 40
                height: 36
                radius: 999
                color: Volume.sourceMuted ? Theme.danger : Theme.surfaceFaint

                Text {
                    anchors.centerIn: parent
                    text: Volume.sourceMuted ? "\u{e02b}" : "\u{e029}"
                    color: Volume.sourceMuted ? Theme.textOnDanger : Theme.textPrimary
                    font.family: Theme.fontIcons
                    font.pixelSize: 16
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Volume.toggleSourceMuted()
                }
            }

            Rectangle {
                width: 40
                height: 36
                radius: 999
                color: Volume.muted ? Theme.danger : Theme.surfaceFaint

                Text {
                    anchors.centerIn: parent
                    text: Volume.muted ? "\u{e33a}" : "\u{e310}"
                    color: Volume.muted ? Theme.textOnDanger : Theme.textPrimary
                    font.family: Theme.fontIcons
                    font.pixelSize: 16
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Volume.toggleSinkMuted()
                }
            }

            Rectangle {
                width: parent.width - 92
                height: 36
                radius: 999
                color: Theme.surfaceFaint

                Text {
                    anchors.centerIn: parent
                    text: "Abrir Discord"
                    color: Theme.textPrimary
                    font.family: Theme.fontUI
                    font.pixelSize: 12
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: openDiscord.running = true
                }

                Process { id: openDiscord; command: ["app-toggle", "discord", "Discord"] }
            }
        }
    }
}
