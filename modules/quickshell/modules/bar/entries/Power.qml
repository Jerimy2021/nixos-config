import QtQuick
import qs.services
import qs.components

Item {
    implicitWidth: 32
    implicitHeight: 32

    IconButton {
        anchors.centerIn: parent
        icon: "\u{e8ac}"
        iconColor: Theme.danger
        active: UiState.powerMenuOpen
        onClicked: UiState.togglePowerMenu()
    }
}
