import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.config
import qs.services

Scope {
    id: root

    readonly property var flow: agent.flow
    readonly property bool shown: agent.isActive && flow !== null
    property string message: ""
    property string actionId: ""

    function submit(value) {
        if (root.flow && root.flow.isResponseRequired) root.flow.submit(value);
    }

    function cancel() {
        if (root.flow) root.flow.cancelAuthenticationRequest();
    }

    onFlowChanged: {
        if (!root.flow) return;
        root.message = root.flow.message;
        root.actionId = root.flow.actionId;
        UiState.closeAll();
    }

    PolkitAgent {
        id: agent
    }

    PanelWindow {
        id: win

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        visible: root.shown || hideDelay.running
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: root.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Connections {
            target: root
            function onShownChanged() {
                input.clear();
                if (root.shown) input.forceActiveFocus();
                else hideDelay.restart();
            }
        }

        Connections {
            target: root.flow
            function onAuthenticationFailed() {
                input.clear();
                shake.restart();
            }
            function onIsResponseRequiredChanged() {
                if (root.flow && root.flow.isResponseRequired) input.forceActiveFocus();
            }
        }

        Timer {
            id: hideDelay
            interval: Theme.durMed + 30
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, ShellConfig.polkitDim)
            opacity: root.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: input.forceActiveFocus()
        }

        Rectangle {
            id: card

            readonly property bool failed: root.flow !== null && root.flow.failed
            readonly property color accent: failed ? Theme.danger : Theme.activeAccent
            property real shakeOffset: 0

            anchors.centerIn: parent
            anchors.horizontalCenterOffset: shakeOffset
            width: ShellConfig.polkitWidth
            height: content.implicitHeight + 48
            radius: ShellConfig.popoutRounding
            color: Theme.tintSurface(Theme.surfaceElevated, Theme.activeAccent, 0.6)
            border.width: 1.4
            border.color: Theme.withAlpha(accent, 0.45)

            opacity: root.shown ? 1 : 0
            scale: root.shown ? 1 : 0.92

            Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
            Behavior on scale { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutBack } }
            Behavior on height { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
            Behavior on border.color { ColorAnimation { duration: Theme.durMed } }

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Theme.withAlpha(card.accent, 0.5)
                shadowBlur: 0.6
                shadowVerticalOffset: 0
                shadowHorizontalOffset: 0
            }

            SequentialAnimation {
                id: shake
                NumberAnimation { target: card; property: "shakeOffset"; to: -10; duration: 50 }
                NumberAnimation { target: card; property: "shakeOffset"; to: 10; duration: 80 }
                NumberAnimation { target: card; property: "shakeOffset"; to: -6; duration: 70 }
                NumberAnimation { target: card; property: "shakeOffset"; to: 0; duration: 60 }
            }

            Column {
                id: content
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 24
                spacing: 14

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 52
                    height: 52
                    radius: 26
                    color: Theme.withAlpha(card.accent, 0.18)

                    Behavior on color { ColorAnimation { duration: Theme.durMed } }

                    Text {
                        anchors.centerIn: parent
                        text: "\u{e897}"
                        color: card.accent
                        font.family: Theme.fontIcons
                        font.pixelSize: 26

                        Behavior on color { ColorAnimation { duration: Theme.durMed } }
                    }
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "Permiso de administrador"
                    color: Theme.textPrimary
                    font.family: Theme.fontUI
                    font.pixelSize: 17
                    font.bold: true
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: root.message
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.fontUI
                    font.pixelSize: 12
                }

                Rectangle {
                    width: parent.width
                    height: 44
                    radius: 14
                    color: Theme.surfaceFaint
                    border.width: 1.4
                    border.color: input.activeFocus ? card.accent : Theme.surfaceBorder

                    Behavior on border.color { ColorAnimation { duration: Theme.durFast } }

                    TextInput {
                        id: input
                        focus: true
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        enabled: root.flow !== null && root.flow.isResponseRequired
                        echoMode: root.flow !== null && root.flow.responseVisible ? TextInput.Normal : TextInput.Password
                        color: Theme.textPrimary
                        selectionColor: Theme.withAlpha(card.accent, 0.4)
                        font.family: Theme.fontUI
                        font.pixelSize: 14
                        onAccepted: {
                            root.submit(text);
                            clear();
                        }
                        Keys.onEscapePressed: root.cancel()

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: input.text.length === 0
                            text: input.enabled ? "Contraseña" : "Comprobando…"
                            color: Theme.textMuted
                            font: input.font
                        }
                    }
                }

                Text {
                    readonly property string extra: root.flow !== null ? root.flow.supplementaryMessage : ""
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    visible: text.length > 0
                    text: extra.length > 0 ? extra : (card.failed ? "Contraseña incorrecta, prueba otra vez" : "")
                    textFormat: Text.PlainText
                    color: card.failed ? Theme.danger : Theme.textMuted
                    font.family: Theme.fontUI
                    font.pixelSize: 11
                }

                Row {
                    width: parent.width
                    spacing: 10

                    component DialogButton: Rectangle {
                        id: btn
                        property string label: ""
                        property bool primary: false
                        signal clicked

                        width: (parent.width - 10) / 2
                        height: 40
                        radius: 14
                        color: primary ? Theme.withAlpha(card.accent, area.containsMouse ? 0.4 : 0.26) : (area.containsMouse ? Theme.surfaceHover : Theme.surfaceFaint)
                        border.width: 1.2
                        border.color: primary ? card.accent : Theme.surfaceBorder

                        Behavior on color { ColorAnimation { duration: Theme.durFast } }

                        Text {
                            anchors.centerIn: parent
                            text: btn.label
                            color: Theme.textPrimary
                            font.family: Theme.fontUI
                            font.pixelSize: 13
                            font.bold: btn.primary
                        }

                        MouseArea {
                            id: area
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: btn.clicked()
                        }
                    }

                    DialogButton {
                        label: "Cancelar"
                        onClicked: root.cancel()
                    }
                    DialogButton {
                        label: "Autorizar"
                        primary: true
                        onClicked: input.accepted()
                    }
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: root.actionId
                    textFormat: Text.PlainText
                    elide: Text.ElideMiddle
                    color: Theme.withAlpha(Theme.textMuted, 0.6)
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                }
            }
        }
    }
}
