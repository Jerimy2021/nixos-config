import QtQuick
import qs.services

Item {
    id: root

    required property var event
    readonly property bool past: !event.allDay && event.end <= Agenda.now

    height: 44
    opacity: past ? 0.45 : 1

    Text {
        id: hour
        x: 4
        width: 44
        anchors.verticalCenter: parent.verticalCenter
        text: root.event.allDay ? "día" : Agenda.clock(root.event.start)
        color: Theme.textMuted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 11
    }

    Rectangle {
        id: bar
        anchors.left: hour.right
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: 3
        height: 30
        radius: 2
        color: root.past ? Theme.surfaceBorder : root.event.allDay ? Theme.activeAccent : Theme.textMuted
    }

    Column {
        anchors.left: bar.right
        anchors.leftMargin: 12
        anchors.right: joinArea.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter

        Text {
            width: parent.width
            text: root.event.title
            textFormat: Text.PlainText
            color: Theme.textPrimary
            font.family: Theme.fontUI
            font.pixelSize: 13
            font.weight: Font.Medium
            maximumLineCount: 1
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: Agenda.describe(root.event)
            textFormat: Text.PlainText
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            maximumLineCount: 1
            elide: Text.ElideRight
        }
    }

    Rectangle {
        id: joinArea
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: root.event.meeting.length > 0 && !root.past
        width: visible ? 32 : 0
        height: 32
        radius: 16
        color: area.containsMouse ? Theme.surfaceHover : "transparent"

        Text {
            anchors.centerIn: parent
            text: "\u{e04b}"
            color: Theme.textMuted
            font.family: Theme.fontIcons
            font.pixelSize: 18
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Agenda.join(root.event)
        }
    }
}
