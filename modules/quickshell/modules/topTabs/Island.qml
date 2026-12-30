import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components

Variants {
    model: ShellConfig.moduleIsland ? Quickshell.screens : []

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: b + cardHeight + 12
        color: "transparent"
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        readonly property int b: ShellConfig.borderThickness
        readonly property int barW: ShellConfig.barWidth
        readonly property int pr: Math.min(ShellConfig.borderRounding, 22)
        readonly property int cardHeight: 38
        readonly property bool pinned: Hypr.emptyOn(modelData)
        readonly property bool shown: !UiState.agendaOpen && (pinned || peek)
        readonly property var next: Agenda.nextEvent
        property bool peek: false

        SystemClock {
            id: clock
            precision: SystemClock.Hours
        }

        Timer {
            id: enter
            interval: 120
            onTriggered: win.peek = true
        }

        Timer {
            id: leave
            interval: 260
            onTriggered: win.peek = false
        }

        Item {
            id: zone
            readonly property real center: win.barW + (win.width - win.barW - win.b) / 2
            x: Math.min(card.x, center - 200)
            width: Math.max(card.width, 400)
            height: win.b + card.height

            HoverHandler {
                onHoveredChanged: {
                    if (hovered) {
                        leave.stop();
                        enter.restart();
                    } else {
                        enter.stop();
                        leave.restart();
                    }
                }
            }
        }

        Rectangle {
            x: zone.center - width / 2
            y: (win.b - height) / 2
            width: 72
            height: 3
            radius: 2
            color: Theme.activeAccent
            opacity: win.shown || UiState.agendaOpen ? 0 : 0.7
            Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
        }

        Rectangle {
            id: card
            x: Math.round(zone.center - width / 2)
            y: win.b
            width: row.implicitWidth + 44
            height: win.shown ? win.cardHeight : 0
            bottomLeftRadius: win.pr
            bottomRightRadius: win.pr
            color: Theme.surface
            clip: true

            Behavior on height {
                NumberAnimation {
                    duration: win.shown ? Theme.durSpring : Theme.durMed
                    easing.type: win.shown ? Easing.BezierSpline : Theme.easeOutCubic
                    easing.bezierCurve: Theme.springCurve
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: ShellConfig.moduleAgenda
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    win.peek = false;
                    UiState.toggleAgenda();
                }
            }

            Row {
                id: row
                anchors.horizontalCenter: parent.horizontalCenter
                y: (win.cardHeight - height) / 2
                spacing: 9

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\u{ebcc}"
                    color: Theme.activeAccent
                    font.family: Theme.fontIcons
                    font.pixelSize: 18
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        var day = clock.date.toLocaleDateString(Agenda.locale, "dddd d");
                        return day.charAt(0).toUpperCase() + day.slice(1);
                    }
                    color: Theme.textPrimary
                    font.family: Theme.fontUI
                    font.pixelSize: 14
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Agenda.configured
                    width: Math.min(implicitWidth, 280)
                    elide: Text.ElideRight
                    text: win.next ? win.next.title + " · " + Agenda.clock(win.next.start) : "Sin eventos"
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.fontUI
                    font.pixelSize: 14
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: ShellConfig.moduleAgenda
                    text: "\u{e5cf}"
                    color: Theme.activeAccent
                    font.family: Theme.fontIcons
                    font.pixelSize: 18
                }
            }
        }

        ConcaveCorner {
            x: card.x - size
            y: win.b
            size: Math.min(win.pr, card.height)
            visible: size > 0
            fillColor: Theme.surface
            corner: "bl"
        }

        ConcaveCorner {
            x: card.x + card.width
            y: win.b
            size: Math.min(win.pr, card.height)
            visible: size > 0
            fillColor: Theme.surface
            corner: "br"
        }

        mask: Region { item: zone }
    }
}
