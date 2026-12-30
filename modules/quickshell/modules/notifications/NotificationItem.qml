import QtQuick
import Quickshell.Services.Notifications
import qs.services

Rectangle {
    id: root

    required property var notification
    property bool leaving: false

    readonly property bool critical: notification ? notification.urgency === NotificationUrgency.Critical : false
    readonly property var actions: NotifServer.visibleActions(notification)
    readonly property string app: NotifServer.appLabel(notification)
    readonly property var style: NotifServer.appStyle(app)

    height: leaving ? 0 : content.implicitHeight + 20
    radius: 12
    color: Theme.surface
    clip: true
    opacity: leaving ? 0 : 1

    transform: Translate {
        x: root.leaving ? 60 : 0
        Behavior on x { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
    }

    Behavior on height {
        enabled: root.leaving
        NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic }
    }
    Behavior on opacity { NumberAnimation { duration: Theme.durMed } }

    Timer {
        interval: Theme.durMed
        running: root.leaving
        onTriggered: NotifServer.dismiss(root.notification)
    }

    MouseArea {
        anchors.fill: parent
        onClicked: NotifServer.openDefault(root.notification)
    }

    Column {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 10
        anchors.leftMargin: 12
        spacing: 2

        Row {
            spacing: 5

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.style.icon
                color: root.style.color
                font.family: Theme.fontIcons
                font.pixelSize: 13
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.app + " · " + NotifServer.age(root.notification)
                textFormat: Text.PlainText
                color: Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 11
            }
        }

        Item {
            width: parent.width
            height: Math.max(title.implicitHeight, 24)

            Text {
                id: title
                anchors.left: parent.left
                anchors.right: closeButton.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: root.notification ? root.notification.summary : ""
                textFormat: Text.PlainText
                color: root.critical ? Theme.danger : Theme.textPrimary
                font.family: Theme.fontUI
                font.pixelSize: 12
                font.weight: Font.Medium
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            RoundButton {
                id: closeButton
                anchors.right: parent.right
                anchors.top: parent.top
                onClicked: root.leaving = true
            }
        }

        Text {
            width: parent.width - 32
            visible: text.length > 0
            text: NotifServer.cleanBody(root.notification)
            textFormat: Text.StyledText
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 12
            lineHeight: 1.15
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
        }

        Row {
            visible: root.actions.length > 0
            topPadding: 6
            spacing: 6

            Repeater {
                model: root.actions

                delegate: PillButton {
                    required property var modelData
                    label: modelData.text
                    bg: root.critical ? Theme.danger : Theme.surfaceHover
                    fg: root.critical ? Theme.textOnDanger : Theme.textPrimary
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
