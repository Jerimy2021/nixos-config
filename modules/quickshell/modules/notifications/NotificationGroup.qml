import QtQuick
import Quickshell
import qs.services

Rectangle {
    id: root

    required property string name

    readonly property var items: NotifServer.itemsFor(name)
    readonly property var style: NotifServer.categoryStyle(name)
    readonly property bool collapsed: !!NotifServer.collapsed[name]

    height: header.height + (collapsed || items.length === 0 ? 0 : list.implicitHeight + 10)
    radius: 18
    color: Theme.surfaceHover
    clip: true

    Behavior on height { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }

    Item {
        id: header
        width: parent.width
        height: 50

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: NotifServer.toggleCollapsed(root.name)
        }

        Rectangle {
            id: badge
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 30
            height: 30
            radius: 10
            color: Theme.surface

            Text {
                anchors.centerIn: parent
                text: root.style.icon
                color: root.style.color
                font.family: Theme.fontIcons
                font.pixelSize: 17
            }
        }

        Row {
            anchors.left: badge.right
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, 150)
                text: root.name
                textFormat: Text.PlainText
                color: Theme.textPrimary
                font.family: Theme.fontUI
                font.pixelSize: 13
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Rectangle {
                visible: root.items.length > 0
                anchors.verticalCenter: parent.verticalCenter
                width: count.implicitWidth + 14
                height: 17
                radius: height / 2
                color: Theme.surface

                Text {
                    id: count
                    anchors.centerIn: parent
                    text: root.items.length
                    color: Theme.textMuted
                    font.family: Theme.fontUI
                    font.pixelSize: 11
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.items.length > 0
                text: "\u{e5cf}"
                rotation: root.collapsed ? -90 : 0
                color: Theme.textMuted
                font.family: Theme.fontIcons
                font.pixelSize: 18

                Behavior on rotation { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
            }
        }

        Text {
            anchors.right: clearButton.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.items.length > 0 ? NotifServer.age(root.items[0]) : "Nada pendiente"
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
        }

        RoundButton {
            id: clearButton
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 26
            implicitHeight: 26
            iconSize: 16
            visible: root.items.length > 0
            onClicked: NotifServer.clearGroup(root.name)
        }
    }

    Column {
        id: list
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 6
        opacity: root.collapsed ? 0 : 1

        Behavior on opacity { NumberAnimation { duration: Theme.durMed } }

        Repeater {
            model: ScriptModel { values: root.items }

            delegate: NotificationItem {
                required property var modelData
                notification: modelData
                width: list.width
            }
        }
    }
}
