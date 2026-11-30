import QtQuick
import Quickshell
import qs.services
import qs.config

Variants {
    model: Quickshell.screens

    PopoutFrame {
        id: win
        screen: modelData
        shown: UiState.bluetoothMenuOpen
        bottomMargin: 95
        cardWidth: 260

        Item {
            width: parent.width
            height: 24

            Text {
                text: "BLUETOOTH"
                color: Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 10
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: BluetoothStatus.powered ? "ON" : "OFF"
                color: BluetoothStatus.powered ? Theme.ok : Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 10
                font.bold: true

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: BluetoothStatus.toggle()
                }
            }
        }

        Text {
            visible: !BluetoothStatus.adapter
            text: "Sin adaptador Bluetooth"
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            font.italic: true
        }

        Text {
            visible: BluetoothStatus.adapter && (!BluetoothStatus.devices || BluetoothStatus.devices.values.length === 0)
            text: "Sin dispositivos emparejados"
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            font.italic: true
        }

        Column {
            id: list
            width: parent.width
            spacing: 6

            Repeater {
                model: BluetoothStatus.devices ? BluetoothStatus.devices.values : []

                delegate: Rectangle {
                    id: row
                    required property var modelData

                    width: list.width
                    height: 40
                    radius: 12
                    color: modelData.connected ? Theme.withAlpha(Theme.activeAccent, 0.16) : (hoverArea.containsMouse ? Theme.surfaceHover : Theme.surfaceFaint)
                    border.width: modelData.connected ? 1.2 : 0
                    border.color: Theme.activeAccent

                    Behavior on color { ColorAnimation { duration: Theme.durFast } }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Text {
                            text: "󰂯"
                            color: modelData.connected ? Theme.activeAccent : Theme.textMuted
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 15
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            width: parent.width - 60
                            text: modelData.name || modelData.deviceName
                            elide: Text.ElideRight
                            color: Theme.textPrimary
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            font.bold: modelData.connected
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

                    MouseArea {
                        id: hoverArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (row.modelData.connected) {
                                row.modelData.disconnect();
                            } else if (row.modelData.paired) {
                                row.modelData.connect();
                            } else {
                                row.modelData.pair();
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 32
            radius: 999
            color: Theme.surfaceFaint

            Text {
                anchors.centerIn: parent
                text: BluetoothStatus.adapter && BluetoothStatus.adapter.discovering ? "Buscando…" : "Buscar dispositivos"
                color: Theme.textPrimary
                font.family: Theme.fontUI
                font.pixelSize: 12
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (BluetoothStatus.adapter) BluetoothStatus.adapter.discovering = true;
                }
            }
        }
    }
}
