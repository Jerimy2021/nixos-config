import QtQuick
import qs.services

Rectangle {
    id: root

    radius: 16
    color: Theme.withAlpha(Launcher.accent, 0.18)

    Text {
        id: icon
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        text: "\u{ea5f}"
        color: Launcher.accent
        font.family: Theme.fontIcons
        font.pixelSize: 26
    }

    Column {
        anchors.left: icon.right
        anchors.leftMargin: 14
        anchors.right: hint.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter

        Text {
            width: parent.width
            text: Launcher.arg.length > 0 ? Launcher.arg : "Ej.: 2^10/4, 15% de 80, 5 km a mi"
            textFormat: Text.PlainText
            color: Theme.textMuted
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: Launcher.arg.length > 0 ? Launcher.calcResult : "…"
            textFormat: Text.PlainText
            color: Theme.textPrimary
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 26
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
    }

    Text {
        id: hint
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        text: "Enter para copiar"
        color: Theme.textMuted
        font.family: Theme.fontUI
        font.pixelSize: 11
    }
}
