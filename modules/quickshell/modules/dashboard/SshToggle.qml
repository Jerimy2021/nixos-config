import QtQuick
import Quickshell
import qs.services

Rectangle {
    id: root

    readonly property color accent: Theme.activeAccent
    readonly property string detail: {
        if (Ssh.busy) return Ssh.active ? "Apagando…" : "Encendiendo…";
        if (!Ssh.active) return "Apagado";
        var target = Ssh.address.length > 0 ? Quickshell.env("USER") + "@" + Ssh.address : "Sin red";
        return Ssh.sessions > 0 ? target + " · " + Ssh.sessions + " conectado" + (Ssh.sessions > 1 ? "s" : "") : target;
    }

    height: 56
    radius: 16
    color: Ssh.active ? Theme.withAlpha(accent, 0.18) : Theme.surfaceFaint
    border.width: 1.4
    border.color: Ssh.active ? accent : Theme.surfaceBorder
    opacity: Ssh.busy ? 0.7 : 1

    Behavior on color { ColorAnimation { duration: Theme.durMed } }
    Behavior on border.color { ColorAnimation { duration: Theme.durMed } }
    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

    Text {
        id: icon
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        text: "\u{eb8e}"
        font.family: Theme.fontIcons
        font.pixelSize: 22
        color: Ssh.active ? root.accent : Theme.textMuted

        Behavior on color { ColorAnimation { duration: Theme.durMed } }
    }

    Column {
        anchors.left: icon.right
        anchors.leftMargin: 14
        anchors.right: track.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            text: "Acceso SSH"
            color: Theme.textPrimary
            font.family: Theme.fontUI
            font.pixelSize: 13
            font.bold: true
        }

        Text {
            width: parent.width
            text: root.detail
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            elide: Text.ElideRight
        }
    }

    Rectangle {
        id: track
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        width: 38
        height: 22
        radius: height / 2
        color: Ssh.active ? root.accent : Theme.surfaceHover

        Behavior on color { ColorAnimation { duration: Theme.durMed } }

        Rectangle {
            x: Ssh.active ? parent.width - width - 3 : 3
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            radius: 8
            color: Ssh.active ? Theme.surfaceElevated : Theme.textMuted

            Behavior on x { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutBack } }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Ssh.toggle()
    }
}
