import QtQuick
import qs.services

Item {
    id: root

    property string icon: "?"
    property color iconColor: Theme.textPrimary
    property color accent: Theme.activeAccent
    property bool active: false
    property real iconRotation: 0

    signal clicked
    signal middleClicked
    signal rightClicked

    implicitWidth: 28
    implicitHeight: 28

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: mouseArea.containsMouse ? Theme.surfaceHover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
    }

    Text {
        anchors.centerIn: parent
        rotation: root.iconRotation
        text: root.icon
        font.family: Theme.fontIcons
        font.pixelSize: 17
        color: root.active ? root.accent : root.iconColor
        Behavior on color { ColorAnimation { duration: Theme.durMed } }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton) root.clicked();
            else if (mouse.button === Qt.MiddleButton) root.middleClicked();
            else if (mouse.button === Qt.RightButton) root.rightClicked();
        }
    }
}
