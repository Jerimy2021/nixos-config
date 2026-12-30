import QtQuick
import qs.services

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property color fg: Theme.textPrimary
    property color bg: Theme.surface
    signal clicked

    height: 34
    radius: 11
    color: area.containsMouse ? Qt.tint(bg, Theme.surfaceHover) : bg
    scale: area.pressed ? 0.95 : 1

    Behavior on color { ColorAnimation { duration: Theme.durFast } }
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeOutCubic } }

    Row {
        anchors.centerIn: parent
        spacing: 5

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.fg
            font.family: Theme.fontIcons
            font.pixelSize: 15
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.fg
            font.family: Theme.fontUI
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
