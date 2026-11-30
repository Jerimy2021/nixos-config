import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.services
import qs.config

Variants {
    model: Quickshell.screens

    PopoutFrame {
        id: win
        screen: modelData
        shown: UiState.mediaMenuOpen
        bottomMargin: 190
        cardWidth: 280

        readonly property var player: {
            var list = Mpris.players.values;
            for (var i = 0; i < list.length; i++) {
                if (list[i].isPlaying) return list[i];
            }
            return list.length > 0 ? list[0] : null;
        }
        readonly property real progress: (win.player && win.player.lengthSupported && win.player.length > 0)
            ? win.player.position / win.player.length
            : 0

        Text {
            visible: !win.player
            width: parent.width
            text: "Nada reproduciendo"
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            font.italic: true
        }

        Row {
            visible: !!win.player
            width: parent.width
            spacing: 12

            Rectangle {
                width: 58
                height: 58
                radius: 14
                color: Theme.withAlpha(Theme.activeAccent, 0.18)

                Image {
                    anchors.fill: parent
                    visible: win.player && win.player.trackArtUrl.length > 0
                    source: win.player ? win.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                }

                Text {
                    anchors.centerIn: parent
                    visible: !win.player || win.player.trackArtUrl.length === 0
                    text: "\u{e019}"
                    color: Theme.activeAccent
                    font.family: Theme.fontIcons
                    font.pixelSize: 26
                }
            }

            Column {
                width: parent.width - 70
                spacing: 2

                Text {
                    width: parent.width
                    text: win.player ? (win.player.trackTitle || "Sin título") : ""
                    elide: Text.ElideRight
                    color: Theme.textPrimary
                    font.family: Theme.fontUI
                    font.pixelSize: 13
                    font.bold: true
                }

                Text {
                    width: parent.width
                    text: win.player ? win.player.trackArtist : ""
                    elide: Text.ElideRight
                    color: Theme.textMuted
                    font.family: Theme.fontUI
                    font.pixelSize: 11
                }

                Text {
                    text: win.player ? win.player.identity : ""
                    color: Theme.spotify
                    font.family: Theme.fontUI
                    font.pixelSize: 10
                }
            }
        }

        Rectangle {
            visible: !!win.player
            width: parent.width
            height: 4
            radius: 2
            color: Theme.surfaceFaint

            Rectangle {
                height: parent.height
                radius: parent.radius
                width: parent.width * win.progress
                color: Theme.activeAccent
                Behavior on width { NumberAnimation { duration: Theme.durFast } }
            }
        }

        Row {
            visible: !!win.player
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 14

            Text {
                text: "\u{e045}"
                color: win.player && win.player.canGoPrevious ? Theme.textPrimary : Theme.textMuted
                font.family: Theme.fontIcons
                font.pixelSize: 20
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    enabled: win.player && win.player.canGoPrevious
                    onClicked: win.player.previous()
                }
            }

            Rectangle {
                width: 40
                height: 40
                radius: win.player && win.player.isPlaying ? 14 : 999
                color: Theme.activeAccent
                anchors.verticalCenter: parent.verticalCenter

                Behavior on radius { NumberAnimation { duration: Theme.durFast } }

                Text {
                    anchors.centerIn: parent
                    text: win.player && win.player.isPlaying ? "\u{e034}" : "\u{e037}"
                    color: Theme.surface
                    font.family: Theme.fontIcons
                    font.pixelSize: 18
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    enabled: win.player && win.player.canTogglePlaying
                    onClicked: win.player.togglePlaying()
                }
            }

            Text {
                text: "\u{e044}"
                color: win.player && win.player.canGoNext ? Theme.textPrimary : Theme.textMuted
                font.family: Theme.fontIcons
                font.pixelSize: 20
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    enabled: win.player && win.player.canGoNext
                    onClicked: win.player.next()
                }
            }
        }
    }
}
