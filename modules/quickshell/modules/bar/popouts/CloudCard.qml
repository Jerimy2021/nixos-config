import QtQuick
import Quickshell
import qs.services

Rectangle {
    id: root

    required property var provider
    property bool listOpen: false
    property bool justCopied: false

    readonly property bool gcp: provider.kind === "gcp"
    readonly property string idValue: gcp ? provider.projectId : provider.account
    readonly property bool valid: provider.status === "active"
    readonly property bool temporary: !gcp && provider.isTemporary
    readonly property color stateColor: valid ? Theme.ok : provider.status === "expired" ? Theme.danger : Theme.textMuted

    height: inner.implicitHeight + 24
    radius: 18
    color: Theme.surfaceHover
    clip: true

    Behavior on height { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }

    Column {
        id: inner
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 8

        Item {
            width: parent.width
            height: 36

            Rectangle {
                id: badge
                width: 36
                height: 36
                radius: 12
                color: Theme.withAlpha(Theme.activeAccent, 0.2)

                Text {
                    anchors.centerIn: parent
                    text: root.provider.label
                    color: Theme.activeAccent
                    font.family: Theme.fontUI
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Column {
                anchors.left: badge.right
                anchors.leftMargin: 10
                anchors.right: state.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: root.gcp ? "Google Cloud" : "AWS"
                    color: Theme.textPrimary
                    font.family: Theme.fontUI
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: root.idValue || "—"
                    color: Theme.textMuted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }
            }

            Rectangle {
                id: state
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: stateText.implicitWidth + 18
                height: 22
                radius: 11
                color: Theme.withAlpha(root.stateColor, 0.18)

                Text {
                    id: stateText
                    anchors.centerIn: parent
                    text: root.valid ? "Válida" : root.provider.status === "expired" ? "Caducada" : "Sin usar"
                    color: root.stateColor
                    font.family: Theme.fontUI
                    font.pixelSize: 11
                    font.weight: Font.Medium
                }
            }
        }

        Rectangle {
            visible: root.temporary
            width: parent.width
            height: 32
            radius: 11
            color: Theme.withAlpha(Theme.warn, 0.16)

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\u{e002}"
                    color: Theme.warn
                    font.family: Theme.fontIcons
                    font.pixelSize: 16
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Perfil temporal: bórralo al terminar"
                    color: Theme.warn
                    font.family: Theme.fontUI
                    font.pixelSize: 12
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 34
            radius: 11
            color: selector.containsMouse ? Qt.tint(Theme.surface, Theme.surfaceHover) : Theme.surface

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.right: arrow.left
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: root.provider.current || "sin perfil"
                color: Theme.textPrimary
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
            }

            Text {
                id: arrow
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "\u{e5cf}"
                rotation: root.listOpen ? 180 : 0
                color: Theme.textMuted
                font.family: Theme.fontIcons
                font.pixelSize: 18

                Behavior on rotation { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
            }

            MouseArea {
                id: selector
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.listOpen = !root.listOpen
            }
        }

        Column {
            width: parent.width
            visible: root.listOpen
            spacing: 2

            Repeater {
                model: root.provider.profiles

                delegate: Rectangle {
                    id: profile
                    required property string modelData
                    readonly property bool current: root.provider.current === modelData

                    width: parent.width
                    height: 32
                    radius: 10
                    color: profileArea.containsMouse ? Theme.surfaceHover : "transparent"

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: profile.current ? "\u{e837}" : "\u{e836}"
                            color: profile.current ? Theme.activeAccent : Theme.textMuted
                            font.family: Theme.fontIcons
                            font.pixelSize: 16
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: profile.modelData
                            color: Theme.textPrimary
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                        }
                    }

                    MouseArea {
                        id: profileArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.provider.activate(profile.modelData);
                            root.listOpen = false;
                        }
                    }
                }
            }
        }

        Row {
            id: buttons
            width: parent.width
            spacing: 6
            readonly property real cell: root.valid ? (width - 6) / 2 : (width - 12) / 3

            CloudButton {
                width: buttons.cell
                icon: "\u{e89e}"
                label: "Consola web"
                fg: Theme.activeAccent
                bg: Theme.withAlpha(Theme.activeAccent, 0.2)
                onClicked: root.provider.openConsole()
            }

            CloudButton {
                width: buttons.cell
                enabled: root.idValue.length > 0
                opacity: enabled ? 1 : 0.5
                icon: root.justCopied ? "\u{e5ca}" : "\u{e14d}"
                label: root.justCopied ? "Copiado" : "Copiar ID"
                fg: root.justCopied ? Theme.ok : Theme.textPrimary
                bg: Theme.surface
                onClicked: {
                    Quickshell.execDetached(["wl-copy", "--", root.idValue]);
                    root.justCopied = true;
                    copiedTimer.restart();
                }
            }

            CloudButton {
                visible: !root.valid
                width: buttons.cell
                icon: "\u{e5d5}"
                label: "Renovar"
                fg: Theme.textOnDanger
                bg: Theme.danger
                onClicked: root.provider.renew()
            }
        }
    }

    Timer {
        id: copiedTimer
        interval: 1500
        onTriggered: root.justCopied = false
    }
}
