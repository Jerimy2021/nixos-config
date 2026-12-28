import QtQuick
import qs.services

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property color fg: Theme.textPrimary
    property color bg: Theme.surfaceFaint
    property int fontSize: 11
    signal clicked

    implicitWidth: row.implicitWidth + 24
    implicitHeight: 28
    radius: height / 2
    color: area.containsMouse ? Qt.tint(root.bg, Theme.surfaceHover) : root.bg

    Behavior on color { ColorAnimation { duration: Theme.durFast } }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            visible: root.icon.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.fg
            font.family: Theme.fontIcons
            font.pixelSize: 17
        }

        Text {
            visible: root.label.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            textFormat: Text.PlainText
            color: root.fg
            font.family: Theme.fontUI
            font.pixelSize: root.fontSize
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
