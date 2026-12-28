import QtQuick
import Quickshell
import Quickshell.Networking
import qs.services
import qs.config

Variants {
    model: Quickshell.screens

    PopoutFrame {
        id: win
        screen: modelData
        shown: UiState.networkMenuOpen
        bottomMargin: 150
        cardWidth: 280

        readonly property var wifiDevice: {
            var devs = Networking.devices ? Networking.devices.values : [];
            for (var i = 0; i < devs.length; i++) {
                if (devs[i].type === DeviceType.Wifi) return devs[i];
            }
            return null;
        }

        onShownChanged: {
            if (wifiDevice) wifiDevice.scannerEnabled = shown;
        }

        Item {
            width: parent.width
            height: 24

            Text {
                text: "WIFI"
                color: Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 10
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: Networking.wifiEnabled ? "ON" : "OFF"
                color: Networking.wifiEnabled ? Theme.ok : Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 10
                font.bold: true

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                }
            }
        }

        Text {
            visible: !win.wifiDevice
            text: "Sin adaptador WiFi detectado"
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            font.italic: true
        }

        Text {
            visible: win.wifiDevice && win.wifiDevice.networks.values.length === 0
            text: "Escaneando…"
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            font.italic: true
        }

        Flickable {
            width: parent.width
            height: Math.min(260, list.implicitHeight)
            contentHeight: list.implicitHeight
            clip: true

        Column {
            id: list
            width: parent.width
            spacing: 6

            Repeater {
                model: {
                    if (!win.wifiDevice) return [];
                    var nets = win.wifiDevice.networks.values.slice();
                    nets.sort((a, b) => b.signalStrength - a.signalStrength);
                    return nets;
                }

                delegate: Rectangle {
                    id: row
                    required property var modelData

                    readonly property bool isOpen: modelData.security === WifiSecurityType.Open
                    readonly property bool needsPassword: !modelData.known && !isOpen
                    property bool expanded: false

                    width: list.width
                    height: expanded ? 84 : 40
                    radius: 12
                    color: modelData.connected ? Theme.withAlpha(Theme.activeAccent, 0.16) : (hoverArea.containsMouse ? Theme.surfaceHover : Theme.surfaceFaint)
                    border.width: modelData.connected ? 1.2 : 0
                    border.color: Theme.activeAccent

                    Behavior on height { NumberAnimation { duration: Theme.durFast } }
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.top: parent.top
                        height: 40
                        spacing: 10

                        Text {
                            text: modelData.signalStrength >= 75 ? "󰤨" : modelData.signalStrength >= 50 ? "󰤥" : modelData.signalStrength >= 25 ? "󰤢" : "󰤟"
                            color: modelData.connected ? Theme.activeAccent : Theme.textMuted
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 15
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            width: parent.width - 70
                            text: modelData.name
                            elide: Text.ElideRight
                            color: Theme.textPrimary
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            font.bold: modelData.connected
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            visible: !row.isOpen
                            text: "󰌾"
                            color: Theme.textMuted
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            visible: modelData.connected
                            text: "✓"
                            color: Theme.activeAccent
                            font.pixelSize: 12
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Row {
                        visible: row.expanded
                        anchors.top: parent.top
                        anchors.topMargin: 44
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        spacing: 6

                        Rectangle {
                            width: parent.width - 60
                            height: 30
                            radius: 8
                            color: Theme.surfaceFaint
                            border.width: 1
                            border.color: Theme.withAlpha(Theme.activeAccent, 0.4)

                            TextInput {
                                id: pskInput
                                anchors.fill: parent
                                anchors.margins: 8
                                color: Theme.textPrimary
                                font.family: Theme.fontUI
                                font.pixelSize: 11
                                echoMode: TextInput.Password
                                focus: row.expanded
                                onAccepted: {
                                    row.modelData.connectWithPsk(text);
                                    row.expanded = false;
                                }
                            }
                        }

                        Rectangle {
                            width: 50
                            height: 30
                            radius: 8
                            color: Theme.withAlpha(Theme.activeAccent, 0.25)

                            Text {
                                anchors.centerIn: parent
                                text: "OK"
                                color: Theme.activeAccent
                                font.family: Theme.fontUI
                                font.pixelSize: 10
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    row.modelData.connectWithPsk(pskInput.text);
                                    row.expanded = false;
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: hoverArea
                        anchors.top: parent.top
                        width: parent.width
                        height: 40
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (row.modelData.connected) return;
                            if (row.needsPassword) {
                                row.expanded = !row.expanded;
                            } else {
                                row.modelData.connect();
                            }
                        }
                    }
                }
            }
        }
        }

        SshToggle {
            width: parent.width
            visible: ShellConfig.moduleSsh
        }
    }
}
