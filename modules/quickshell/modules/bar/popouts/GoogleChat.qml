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
        shown: UiState.googleChatMenuOpen
        bottomMargin: 230
        cardWidth: 290

        readonly property var items: NotifServer.history.filter(n => {
            var hay = (n.appName + " " + n.summary + " " + n.body).toLowerCase();
            return hay.indexOf("chat.google.com") !== -1 || hay.indexOf("google chat") !== -1;
        })

        Item {
            width: parent.width
            height: 24

            Text {
                text: "\u{e0b7}"
                color: Theme.googleChat
                font.family: Theme.fontIcons
                font.pixelSize: 18
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 26
                anchors.verticalCenter: parent.verticalCenter
                text: "Google Chat"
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
                color: Theme.withAlpha(Theme.googleChat, 0.22)

                Text {
                    id: countText
                    anchors.centerIn: parent
                    text: win.items.length
                    color: Theme.googleChat
                    font.family: Theme.fontUI
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }

        Text {
            visible: win.items.length === 0
            text: "Sin conversaciones nuevas"
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            font.italic: true
        }

        Flickable {
            width: parent.width
            height: Math.min(220, list.implicitHeight)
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

        Rectangle {
            width: parent.width
            height: 32
            radius: 999
            color: Theme.surfaceFaint

            Text {
                anchors.centerIn: parent
                text: "Abrir Google Chat"
                color: Theme.textPrimary
                font.family: Theme.fontUI
                font.pixelSize: 12
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: openChat.running = true
            }

            Process { id: openChat; command: ["firefox", "--new-window", "https://chat.google.com/"] }
        }
    }
}
