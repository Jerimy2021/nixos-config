import QtQuick
import qs.config
import qs.services
import qs.services.cloud
import qs.components

Item {
    id: root
    implicitWidth: 32
    implicitHeight: pill.height

    readonly property bool cloudExpired: CloudGcp.status === "expired" || CloudAws.status === "expired"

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
                visible: ShellConfig.moduleCloud
                icon: "\u{e2bd}"
                iconColor: root.cloudExpired ? Theme.danger : Theme.textPrimary
                accent: root.cloudExpired ? Theme.danger : Theme.activeAccent
                active: UiState.cloudMenuOpen
                onClicked: UiState.toggleCloudMenu()
            }

            IconButton {
                id: bell
                icon: NotifServer.dndEnabled ? "\u{e7f6}" : "\u{e7f4}"
                active: UiState.notifCenterOpen
                onClicked: UiState.toggleNotifCenter()
                onMiddleClicked: NotifServer.toggleDnd()

                SequentialAnimation {
                    id: ring
                    NumberAnimation { target: bell; property: "iconRotation"; to: 22; duration: 120; easing.type: Easing.OutQuad }
                    NumberAnimation { target: bell; property: "iconRotation"; to: -18; duration: 150; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: bell; property: "iconRotation"; to: 10; duration: 140; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: bell; property: "iconRotation"; to: 0; duration: 180; easing.type: Easing.OutQuad }
                }

                Connections {
                    target: NotifServer
                    function onArrived() { ring.restart(); }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.rightMargin: -1
                    width: Math.max(15, count.implicitWidth + 6)
                    height: 15
                    radius: height / 2
                    color: NotifServer.hasUrgent ? Theme.danger : Theme.activeAccent
                    scale: NotifServer.unread > 0 ? 1 : 0

                    Behavior on scale { SpringAnim {} }

                    Text {
                        id: count
                        anchors.centerIn: parent
                        text: NotifServer.unread > 9 ? "9+" : Math.max(1, NotifServer.unread)
                        color: Theme.textOnAccent
                        font.family: Theme.fontUI
                        font.pixelSize: 10
                        font.weight: Font.Bold
                    }
                }
            }
        }
    }
}
