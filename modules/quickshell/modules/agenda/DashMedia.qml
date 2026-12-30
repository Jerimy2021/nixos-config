import QtQuick
import QtQuick.Effects
import Quickshell.Services.Mpris
import qs.services

Rectangle {
    id: root

    readonly property var player: {
        var list = Mpris.players.values;
        return list.find(p => p.isPlaying) || list[0] || null;
    }
    readonly property bool playing: player ? player.isPlaying : false
    readonly property real progress: player && player.lengthSupported && player.length > 0 ? Math.min(1, player.position / player.length) : 0

    radius: 20
    color: Theme.surfaceHover

    Timer {
        interval: 1000
        running: UiState.agendaOpen && root.playing
        repeat: true
        onTriggered: if (root.player) root.player.positionChanged()
    }

    Rectangle {
        id: cover
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        width: 92
        height: 92
        radius: 20
        color: Theme.withAlpha(Theme.activeAccent, 0.2)

        Text {
            anchors.centerIn: parent
            visible: art.status !== Image.Ready
            text: "\u{e405}"
            color: Theme.activeAccent
            font.family: Theme.fontIcons
            font.pixelSize: 38
        }

        Image {
            id: art
            anchors.fill: parent
            visible: false
            source: root.player ? root.player.trackArtUrl : ""
            sourceSize.width: 184
            sourceSize.height: 184
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        Rectangle {
            id: shape
            anchors.fill: parent
            radius: parent.radius
            visible: false
            layer.enabled: true
        }

        MultiEffect {
            anchors.fill: parent
            visible: art.status === Image.Ready
            source: art
            maskEnabled: true
            maskSource: shape
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
    }

    Column {
        anchors.left: cover.right
        anchors.leftMargin: 14
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3

        Text {
            width: parent.width
            text: root.player ? root.player.trackTitle || "Sin título" : "Nada sonando"
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.textPrimary
            font.family: Theme.fontUI
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        Text {
            width: parent.width
            text: root.player ? root.player.trackArtist || root.player.identity : "Abre Spotify o un video"
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 12
        }

        Item { width: 1; height: 4 }

        Rectangle {
            width: parent.width
            height: 4
            radius: 2
            visible: root.player !== null
            color: Theme.surfaceBorder

            Rectangle {
                width: parent.width * root.progress
                height: parent.height
                radius: 2
                color: Theme.activeAccent
            }
        }

        Item { width: 1; height: 4 }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.player !== null
            spacing: 10

            Control {
                icon: "\u{e045}"
                enabled: root.player ? root.player.canGoPrevious : false
                onClicked: root.player.previous()
            }

            Rectangle {
                width: 44
                height: 34
                radius: root.playing ? 12 : 17
                color: Theme.activeAccent

                Behavior on radius { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }

                Text {
                    anchors.centerIn: parent
                    text: root.playing ? "\u{e034}" : "\u{e037}"
                    color: Theme.textOnAccent
                    font.family: Theme.fontIcons
                    font.pixelSize: 22
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.player && root.player.canTogglePlaying) root.player.togglePlaying()
                }
            }

            Control {
                icon: "\u{e044}"
                enabled: root.player ? root.player.canGoNext : false
                onClicked: root.player.next()
            }
        }
    }

    component Control: Item {
        id: control
        property string icon: ""
        signal clicked

        width: 30
        height: 34
        opacity: enabled ? 1 : 0.4

        Text {
            anchors.centerIn: parent
            text: control.icon
            color: Theme.textPrimary
            font.family: Theme.fontIcons
            font.pixelSize: 24
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: control.clicked()
        }
    }
}
