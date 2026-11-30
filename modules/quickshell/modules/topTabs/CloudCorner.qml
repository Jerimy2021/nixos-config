import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.services.cloud
import qs.components

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }
        visible: ShellConfig.moduleCloud
        color: "transparent"
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: UiState.cloudMenuOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        readonly property int b: ShellConfig.borderThickness
        readonly property int pr: Math.min(ShellConfig.borderRounding, 22)
        readonly property real tabH: b + 30
        readonly property var providers: [CloudGcp, CloudAws]
        readonly property real cardWidth: 360
        readonly property real cardX: win.width - cardWidth

        MouseArea {
            anchors.fill: parent
            enabled: UiState.cloudMenuOpen
            onClicked: UiState.closeAll()
        }

        Rectangle {
            id: card
            x: win.cardX
            y: 0
            width: win.cardWidth
            height: UiState.cloudMenuOpen ? Math.min(win.height - 20, body.implicitHeight + win.tabH + 20) : win.tabH
            topLeftRadius: 0
            topRightRadius: 0
            bottomRightRadius: 0
            bottomLeftRadius: win.pr
            color: Theme.surface
            clip: true

            Behavior on height { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }

            MouseArea { anchors.fill: parent; enabled: UiState.cloudMenuOpen }

            Row {
                id: head
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.top: parent.top
                anchors.topMargin: win.b
                height: 30
                spacing: 6

                Text {
                    text: "\u{e2bd}"
                    color: Theme.textMuted
                    font.family: Theme.fontIcons
                    font.pixelSize: 16
                    anchors.verticalCenter: parent.verticalCenter
                }

                Repeater {
                    model: win.providers

                    delegate: Rectangle {
                        required property var modelData

                        width: chipRow.implicitWidth + 14
                        height: 24
                        radius: 999
                        color: "transparent"
                        anchors.verticalCenter: parent.verticalCenter

                        Row {
                            id: chipRow
                            anchors.centerIn: parent
                            spacing: 5

                            Rectangle {
                                width: 7
                                height: 7
                                radius: 3.5
                                anchors.verticalCenter: parent.verticalCenter
                                color: modelData.status === "active" ? Theme.ok : Theme.danger
                            }

                            Text {
                                text: modelData.label
                                color: Theme.textPrimary
                                font.family: Theme.fontUI
                                font.pixelSize: 11
                                font.bold: true
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: UiState.toggleCloudMenu()
                        }
                    }
                }
            }

            Column {
                id: body
                visible: UiState.cloudMenuOpen
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: win.tabH + 10
                anchors.margins: 16
                spacing: 10

                Repeater {
                    model: win.providers

                    delegate: Rectangle {
                        id: providerCard
                        required property var modelData
                        property bool listOpen: false

                        width: parent.width
                        height: inner.implicitHeight + 24
                        radius: 16
                        color: Theme.surfaceFaint

                        Behavior on height { NumberAnimation { duration: Theme.durFast } }

                        Column {
                            id: inner
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 12
                            spacing: 8

                            Item {
                                width: parent.width
                                height: 34

                                Rectangle {
                                    width: 34
                                    height: 34
                                    radius: 10
                                    color: Theme.withAlpha(Theme.activeAccent, 0.18)

                                    Text {
                                        anchors.centerIn: parent
                                        text: providerCard.modelData.label
                                        color: Theme.activeAccent
                                        font.family: Theme.fontUI
                                        font.pixelSize: 9
                                        font.bold: true
                                    }
                                }

                                Column {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 44
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 1

                                    Text {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        text: providerCard.modelData.kind === "gcp" ? "Google Cloud" : "AWS"
                                        color: Theme.textPrimary
                                        font.family: Theme.fontUI
                                        font.pixelSize: 13
                                        font.bold: true
                                    }

                                    Text {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        text: providerCard.modelData.account || "—"
                                        color: Theme.textMuted
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 10
                                    }
                                }

                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: statusText.implicitWidth + 16
                                    height: 20
                                    radius: 10
                                    color: providerCard.modelData.status === "active" ? Theme.withAlpha(Theme.ok, 0.18) : Theme.withAlpha(Theme.danger, 0.18)

                                    Text {
                                        id: statusText
                                        anchors.centerIn: parent
                                        text: providerCard.modelData.status === "active" ? "Activa" : (providerCard.modelData.status === "expired" ? "Expirada" : "Desconocida")
                                        color: providerCard.modelData.status === "active" ? Theme.ok : Theme.danger
                                        font.family: Theme.fontUI
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                }
                            }

                            Row {
                                width: parent.width
                                spacing: 6

                                Rectangle {
                                    width: parent.width - (providerCard.modelData.status === "expired" ? 170 : 90)
                                    height: 32
                                    radius: 10
                                    color: Theme.surface
                                    border.width: 1
                                    border.color: Theme.withAlpha(Theme.textMuted, 0.3)

                                    Row {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 10
                                        anchors.right: parent.right
                                        anchors.rightMargin: 10
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 6

                                        Text {
                                            width: parent.width - 20
                                            elide: Text.ElideRight
                                            text: providerCard.modelData.current || "sin perfil"
                                            color: Theme.textPrimary
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 11
                                        }

                                        Text {
                                            text: providerCard.listOpen ? "\u{e5ce}" : "\u{e5d7}"
                                            color: Theme.textMuted
                                            font.family: Theme.fontIcons
                                            font.pixelSize: 14
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: providerCard.listOpen = !providerCard.listOpen
                                    }
                                }

                                Rectangle {
                                    visible: providerCard.modelData.status === "expired"
                                    width: 80
                                    height: 32
                                    radius: 10
                                    color: Theme.danger

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 4

                                        Text {
                                            text: "\u{e5d5}"
                                            color: Theme.textOnDanger
                                            font.family: Theme.fontIcons
                                            font.pixelSize: 14
                                        }

                                        Text {
                                            text: "Renovar"
                                            color: Theme.textOnDanger
                                            font.family: Theme.fontUI
                                            font.pixelSize: 11
                                            font.bold: true
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: providerCard.modelData.renew()
                                    }
                                }

                                Rectangle {
                                    width: 80
                                    height: 32
                                    radius: 10
                                    color: Theme.withAlpha(Theme.activeAccent, 0.25)

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 4

                                        Text {
                                            text: "\u{eb8e}"
                                            color: Theme.activeAccent
                                            font.family: Theme.fontIcons
                                            font.pixelSize: 14
                                        }

                                        Text {
                                            text: "Terminal"
                                            color: Theme.activeAccent
                                            font.family: Theme.fontUI
                                            font.pixelSize: 11
                                            font.bold: true
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: providerCard.modelData.openTerminal()
                                    }
                                }
                            }

                            Column {
                                width: parent.width
                                visible: providerCard.listOpen
                                spacing: 4

                                Repeater {
                                    model: providerCard.modelData.profiles

                                    delegate: Rectangle {
                                        required property string modelData
                                        readonly property bool isCurrent: providerCard.modelData.current === modelData

                                        width: parent.width
                                        height: 28
                                        radius: 8
                                        color: profileHover.containsMouse ? Theme.surfaceHover : "transparent"

                                        Row {
                                            anchors.left: parent.left
                                            anchors.leftMargin: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 8

                                            Text {
                                                text: isCurrent ? "\u{e837}" : "\u{e836}"
                                                color: isCurrent ? Theme.activeAccent : Theme.textMuted
                                                font.family: Theme.fontIcons
                                                font.pixelSize: 14
                                            }

                                            Text {
                                                text: modelData
                                                color: Theme.textPrimary
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 11
                                            }
                                        }

                                        MouseArea {
                                            id: profileHover
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                providerCard.modelData.activate(modelData);
                                                providerCard.listOpen = false;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        ConcaveCorner {
            x: win.cardX - win.pr
            y: win.b
            size: win.pr
            fillColor: Theme.surface
            corner: "bl"
        }

        mask: Region {
            Region { x: card.x; y: card.y; width: card.width; height: card.height }
            Region { x: win.cardX - win.pr; y: win.b; width: win.pr; height: win.pr }
        }
    }
}
