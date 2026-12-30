import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.services.cloud

Variants {
    model: ShellConfig.moduleCloud ? Quickshell.screens : []

    PopoutFrame {
        id: win
        screen: modelData
        shown: UiState.cloudMenuOpen
        bottomMargin: 140
        cardWidth: 400

        CloudCard {
            width: parent.width
            provider: CloudGcp
        }

        CloudCard {
            width: parent.width
            provider: CloudAws
        }
    }
}
