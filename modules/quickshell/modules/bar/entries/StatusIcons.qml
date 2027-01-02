import QtQuick
import qs.config
import qs.services
import qs.components

Item {
    id: root
    implicitWidth: 32
    implicitHeight: pill.height

    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        width: 32
        height: column.implicitHeight + 8
        radius: width / 2
        color: Theme.surface

        Column {
            id: column
            anchors.centerIn: parent
            spacing: 2

            IconButton {
                visible: ShellConfig.moduleSsh && Ssh.active
                icon: "\u{eb8e}"
                iconColor: Theme.warn
                onClicked: UiState.toggleNetworkMenu()
            }

            IconButton {
                icon: "\u{e63e}"
                active: Network.connected || UiState.networkMenuOpen
                onClicked: UiState.toggleNetworkMenu()
            }

            IconButton {
                visible: Hdmi.connected
                icon: "\u{ef5b}"
                active: UiState.hdmiMenuOpen
                onClicked: UiState.toggleHdmiMenu()
            }

            IconButton {
                icon: Volume.muted ? "\u{e04f}" : "\u{e050}"
                active: UiState.audioMenuOpen
                onClicked: UiState.toggleAudioMenu()
                onRightClicked: Volume.toggleSinkMuted()
            }

            IconButton {
                icon: "\u{e1a7}"
                active: BluetoothStatus.powered || UiState.bluetoothMenuOpen
                onClicked: UiState.toggleBluetoothMenu()
            }

            IconButton {
                icon: "\u{e1a4}"
                iconRotation: 90
                active: Battery.charging || UiState.batteryMenuOpen
                iconColor: Battery.present && Battery.percent <= 15 && !Battery.charging ? Theme.danger : Theme.textPrimary
                onClicked: UiState.toggleBatteryMenu()
            }
        }
    }
}
