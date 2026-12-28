import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import qs.services

Variants {
    model: Quickshell.screens

    PopoutFrame {
        id: win
        screen: modelData
        shown: UiState.powerMenuOpen
        bottomMargin: 55
        cardWidth: 340

        property string hint: ""

        Item {
            width: parent.width
            height: 24

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "ENERGÍA"
                color: Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 10
                font.bold: true
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: win.hint.length > 0 ? win.hint : "Mantén presionado"
                color: win.hint.length > 0 ? Theme.textPrimary : Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 11
            }
        }

        Row {
            id: actions
            spacing: 12

            component ActionButton: Item {
                id: btn
                property string icon: "?"
                property string label: ""
                property color accent: Theme.activeAccent
                property real holdProgress: 0
                signal confirmed

                width: 52
                height: 52

                Rectangle {
                    id: circle
                    anchors.centerIn: parent
                    width: 44
                    height: 44
                    radius: 22
                    color: hoverArea.containsMouse ? Theme.withAlpha(btn.accent, 0.22) : Theme.surfaceFaint
                    border.width: 1.2
                    border.color: Theme.withAlpha(btn.accent, 0.4)

                    Behavior on color { ColorAnimation { duration: Theme.durFast } }

                    Text {
                        anchors.centerIn: parent
                        text: btn.icon
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 18
                        color: btn.accent
                    }
                }

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    visible: btn.holdProgress > 0.001

                    ShapePath {
                        strokeWidth: 3
                        strokeColor: btn.accent
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            centerX: btn.width / 2
                            centerY: btn.height / 2
                            radiusX: btn.width / 2 - 2
                            radiusY: btn.height / 2 - 2
                            startAngle: -90
                            sweepAngle: btn.holdProgress * 360
                        }
                    }
                }

                NumberAnimation {
                    id: holdAnim
                    target: btn
                    property: "holdProgress"
                    from: 0
                    to: 1
                    duration: 600
                    onFinished: {
                        if (btn.holdProgress >= 1) {
                            btn.confirmed();
                            btn.holdProgress = 0;
                        }
                    }
                }

                NumberAnimation {
                    id: releaseAnim
                    target: btn
                    property: "holdProgress"
                    to: 0
                    duration: Theme.durFast
                }

                MouseArea {
                    id: hoverArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onContainsMouseChanged: {
                        if (containsMouse) win.hint = btn.label;
                        else if (win.hint === btn.label) win.hint = "";
                    }

                    onPressed: {
                        releaseAnim.stop();
                        btn.holdProgress = 0;
                        holdAnim.restart();
                    }
                    onReleased: {
                        if (btn.holdProgress < 1) {
                            holdAnim.stop();
                            releaseAnim.restart();
                        }
                    }
                    onCanceled: {
                        holdAnim.stop();
                        releaseAnim.restart();
                    }
                }
            }

            ActionButton {
                icon: "󰌾"
                label: "Bloquear"
                accent: Theme.activeAccent
                onConfirmed: { lockProc.running = true; UiState.closeAll(); }
            }
            ActionButton {
                icon: "󰤄"
                label: "Suspender"
                accent: Theme.activeAccent
                onConfirmed: { suspendProc.running = true; UiState.closeAll(); }
            }
            ActionButton {
                icon: "󰍃"
                label: "Cerrar sesión"
                accent: Theme.warn
                onConfirmed: { logoutProc.running = true; UiState.closeAll(); }
            }
            ActionButton {
                icon: "󰜉"
                label: "Reiniciar"
                accent: Theme.danger
                onConfirmed: { rebootProc.running = true; UiState.closeAll(); }
            }
            ActionButton {
                icon: "󰐥"
                label: "Apagar"
                accent: Theme.danger
                onConfirmed: { shutdownProc.running = true; UiState.closeAll(); }
            }
        }

        Process { id: lockProc; command: ["atmosfera-bloqueo"] }
        Process { id: suspendProc; command: ["systemctl", "suspend"] }
        Process { id: logoutProc; command: ["hyprctl", "dispatch", "hl.dsp.exit()"] }
        Process { id: rebootProc; command: ["systemctl", "reboot"] }
        Process { id: shutdownProc; command: ["systemctl", "poweroff"] }
    }
}
