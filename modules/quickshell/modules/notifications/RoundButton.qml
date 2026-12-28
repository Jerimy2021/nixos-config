import QtQuick
import qs.services

Rectangle {
    id: root

    property string icon: "\u{e14c}"
    property int iconSize: 15
    signal clicked

    implicitWidth: 24
    implicitHeight: 24
    radius: height / 2
    color: area.containsMouse ? Theme.surfaceHover : "transparent"

    Behavior on color { ColorAnimation { duration: Theme.durFast } }

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: Theme.textPrimary
        font.family: Theme.fontIcons
        font.pixelSize: root.iconSize
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
