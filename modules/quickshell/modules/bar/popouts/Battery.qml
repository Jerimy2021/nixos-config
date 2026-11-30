import QtQuick
import Quickshell
import qs.services
import qs.config

Variants {
    model: Quickshell.screens

    PopoutFrame {
        id: win
        screen: modelData
        shown: UiState.batteryMenuOpen
        bottomMargin: 55
        cardWidth: 240

        readonly property var profileMeta: ({
            "power-saver": { icon: "\u{ea35}", label: "Ahorro" },
            "balanced": { icon: "\u{eaf6}", label: "Equilibrado" },
            "performance": { icon: "\u{ea0b}", label: "Rendimiento" }
        })

        Item {
            width: parent.width
            height: 28

            Text {
                id: percentText
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.percent + "%"
                color: Theme.textPrimary
                font.family: Theme.fontUI
                font.pixelSize: 22
                font.bold: true
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: percentText.right
                anchors.leftMargin: 8
                text: Battery.charging ? "Cargando" : (Battery.fullyCharged ? "Cargado" : "Desconectado")
                color: Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 11
            }
        }

        Rectangle {
            width: parent.width
            height: 6
            radius: 3
            color: Theme.surfaceFaint

            Rectangle {
                height: parent.height
                radius: parent.radius
                width: parent.width * (Battery.percent / 100)
                color: Battery.percent <= 15 && !Battery.charging ? Theme.danger : Theme.activeAccent
                Behavior on width { NumberAnimation { duration: Theme.durMed } }
                Behavior on color { ColorAnimation { duration: Theme.durMed } }
            }
        }

        Column {
            width: parent.width
            visible: PowerProfiles.available
            spacing: 6

            Text {
                text: "PERFIL DE ENERGÍA"
                color: Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 10
                font.bold: true
            }

            Row {
                width: parent.width
                spacing: 4

                Repeater {
                    model: PowerProfiles.profiles

                    delegate: Rectangle {
                        id: tile
                        required property string modelData
                        readonly property bool active: PowerProfiles.current === modelData

                        width: (win.cardWidth - 32 - 8) / 3
                        height: 44
                        radius: 10
                        color: active ? Theme.withAlpha(Theme.activeAccent, 0.22) : Theme.surfaceFaint
                        border.width: active ? 1.2 : 0
                        border.color: Theme.activeAccent

                        Behavior on color { ColorAnimation { duration: Theme.durFast } }

                        Column {
                            anchors.centerIn: parent
                            spacing: 2

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: win.profileMeta[tile.modelData].icon
                                color: tile.active ? Theme.activeAccent : Theme.textPrimary
                                font.family: Theme.fontIcons
                                font.pixelSize: 16
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: win.profileMeta[tile.modelData].label
                                color: Theme.textMuted
                                font.family: Theme.fontUI
                                font.pixelSize: 9
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: PowerProfiles.set(tile.modelData)
                        }
                    }
                }
            }
        }
    }
}
