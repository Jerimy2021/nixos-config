import QtQuick
import qs.services

Item {
    implicitWidth: 32
    implicitHeight: 32

    Text {
        anchors.centerIn: parent
        text: ""
        font.family: Theme.fontIcons
        font.pixelSize: 24
        color: Theme.activeAccent
        Behavior on color { ColorAnimation { duration: Theme.durSlow } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: UiState.toggleDashboard()
    }
}
