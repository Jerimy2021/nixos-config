import QtQuick
import qs.services
import qs.modules.notifications

Rectangle {
    id: root

    property var event: null
    readonly property bool snoozed: event !== null && Agenda.reminders[event.id] !== undefined && !Agenda.notified[event.id]

    height: content.implicitHeight + 28
    radius: 18
    color: Theme.withAlpha(Theme.activeAccent, 0.16)

    Column {
        id: content
        x: 14
        y: 14
        width: parent.width - 28

        Row {
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "\u{e7f7}"
                color: Theme.activeAccent
                font.family: Theme.fontIcons
                font.pixelSize: 15
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.event ? Agenda.countdown(root.event) : ""
                color: Theme.activeAccent
                font.family: Theme.fontUI
                font.pixelSize: 11
                font.weight: Font.Medium
            }
        }

        Text {
            width: parent.width
            topPadding: 6
            text: root.event ? root.event.title : ""
            textFormat: Text.PlainText
            color: Theme.textPrimary
            font.family: Theme.fontUI
            font.pixelSize: 16
            font.weight: Font.Medium
            maximumLineCount: 1
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            topPadding: 2
            text: root.event ? Agenda.describe(root.event) : ""
            textFormat: Text.PlainText
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 12
            maximumLineCount: 1
            elide: Text.ElideRight
        }

        Item { width: 1; height: 12 }

        Row {
            spacing: 6

            PillButton {
                visible: root.event !== null && root.event.meeting.length > 0
                implicitHeight: 34
                fontSize: 12
                icon: "\u{e04b}"
                label: "Unirse"
                bg: Theme.activeAccent
                fg: Theme.surfaceElevated
                onClicked: Agenda.join(root.event)
            }

            PillButton {
                implicitHeight: 34
                fontSize: 12
                label: root.snoozed ? "Aviso a las " + Agenda.clock(Agenda.reminderAt(root.event)) : "Posponer 10 min"
                bg: Theme.surfaceHover
                onClicked: Agenda.snooze(root.event)
            }
        }
    }
}
