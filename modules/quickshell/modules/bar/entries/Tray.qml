import QtQuick
import Quickshell.Io
import qs.services
import qs.components

Item {
    id: root
    implicitWidth: 32
    implicitHeight: pill.height

    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        width: 32
        height: column.implicitHeight + 8
        radius: width / 2
        color: Theme.surface

        Column {
            id: column
            anchors.centerIn: parent
            spacing: 2

            IconButton {
                icon: "\u{e0bf}"
                iconColor: Theme.discord
                active: Hypr.hasClass("discord") || UiState.discordMenuOpen
                onClicked: UiState.toggleDiscordMenu()
                onMiddleClicked: discordToggle.running = true

                Process { id: discordToggle; command: ["app-toggle", "discord", "Discord"] }
            }

            IconButton {
                icon: "\u{e0b7}"
                iconColor: Theme.googleChat
                active: UiState.googleChatMenuOpen
                onClicked: UiState.toggleGoogleChatMenu()
            }

            IconButton {
                icon: "\u{e1b8}"
                iconColor: Theme.spotify
                active: Hypr.hasClass("Spotify") || UiState.mediaMenuOpen
                onClicked: UiState.toggleMediaMenu()
                onMiddleClicked: spotifyToggle.running = true

                Process { id: spotifyToggle; command: ["app-toggle", "Spotify", "spotify"] }
            }
        }
    }
}
