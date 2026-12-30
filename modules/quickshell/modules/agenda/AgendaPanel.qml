import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components
import qs.modules.notifications

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property var monitor: Hyprland.focusedMonitor
        readonly property bool here: monitor ? monitor.name === modelData.name : modelData === Quickshell.screens[0]
        readonly property bool shown: UiState.agendaOpen && here
        readonly property int b: ShellConfig.borderThickness
        readonly property int pr: Math.min(ShellConfig.borderRounding, ShellConfig.popoutRounding)
        readonly property bool wide: width - ShellConfig.barWidth - b >= fullWidth + 80
        readonly property int side: 266
        readonly property int aside: 300
        readonly property int fullWidth: side + ShellConfig.agendaWidth + aside + 56
        readonly property var next: Agenda.isToday ? Agenda.nextEvent : null
        readonly property var listed: Agenda.dayEvents.filter(e => !win.next || e.id !== win.next.id)

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }
        color: "transparent"
        visible: shown || hideDelay.running
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onShownChanged: {
            if (shown) panel.forceActiveFocus();
            else {
                weather.close();
                hideDelay.restart();
            }
        }

        Timer {
            id: hideDelay
            interval: Theme.durMed + 60
        }

        MouseArea {
            anchors.fill: parent
            enabled: win.shown
            onClicked: UiState.closeAll()
        }

        Item {
            id: panel
            width: win.shown ? win.wide ? win.fullWidth : ShellConfig.agendaWidth + 28 : 320
            height: win.shown ? Math.max(win.wide ? 400 : 0, content.implicitHeight + 56) : 0
            x: Math.round(ShellConfig.barWidth + (win.width - ShellConfig.barWidth - win.b - width) / 2)
            y: win.b
            focus: true
            Keys.onEscapePressed: UiState.closeAll()

            Behavior on width { Grow {} }
            Behavior on height { Grow {} }

            Rectangle {
                anchors.fill: parent
                bottomLeftRadius: ShellConfig.borderRounding
                bottomRightRadius: ShellConfig.borderRounding
                color: Theme.surfaceElevated

                MouseArea { anchors.fill: parent }
            }

            ConcaveCorner {
                x: -size
                size: Math.min(win.pr, panel.height)
                visible: size > 0
                fillColor: Theme.surfaceElevated
                corner: "bl"
            }

            ConcaveCorner {
                x: panel.width
                size: Math.min(win.pr, panel.height)
                visible: size > 0
                fillColor: Theme.surfaceElevated
                corner: "br"
            }

            Item {
                anchors.fill: parent
                clip: true

                Item {
                    id: board
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: win.wide ? win.fullWidth : ShellConfig.agendaWidth + 28
                    height: Math.max(win.wide ? 400 : 0, content.implicitHeight + 56)

                    DashClock {
                        visible: win.wide
                        x: 14
                        width: win.side
                        height: parent.height - 28
                        opacity: win.shown ? 1 : 0
                        y: win.shown ? 14 : 44
                        Behavior on y { SpringAnim {} }
                        Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
                    }

                    Column {
                        visible: win.wide
                        x: win.side + ShellConfig.agendaWidth + 42
                        y: win.shown ? 14 : 84
                        width: win.aside
                        spacing: 14
                        opacity: win.shown ? 1 : 0
                        Behavior on y { SpringAnim {} }
                        Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
                        readonly property real cell: (board.height - 42) / 2

                        DashMedia {
                            width: parent.width
                            height: parent.cell
                        }

                        DashStats {
                            width: parent.width
                            height: parent.cell
                        }
                    }

                    Rectangle {
                        x: win.wide ? win.side + 28 : 14
                        y: win.shown ? 14 : 64
                        width: ShellConfig.agendaWidth
                        height: parent.height - 28
                        radius: 20
                        color: Theme.surfaceHover
                        opacity: win.shown ? 1 : 0
                        Behavior on y { SpringAnim {} }
                        Behavior on opacity { NumberAnimation { duration: Theme.durMed } }

                        Column {
                            id: content
                            x: 16
                            y: 14
                            width: parent.width - 32

                            Item {
                                width: parent.width
                                height: 38

                                Column {
                                    x: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 2

                                    Text {
                                        text: Agenda.title
                                        color: Theme.textPrimary
                                        font.family: Theme.fontUI
                                        font.pixelSize: 16
                                        font.weight: Font.Medium
                                    }

                                    Text {
                                        text: Agenda.summary
                                        color: Agenda.error === "link" ? Theme.danger : Theme.textMuted
                                        font.family: Theme.fontUI
                                        font.pixelSize: 11
                                    }
                                }

                                AgendaWeather {
                                    id: weather
                                    anchors.right: parent.right
                                    anchors.rightMargin: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    onClosed: panel.forceActiveFocus()
                                }
                            }

                            Item { width: 1; height: 12 }

                            Row {
                                id: weekRow
                                width: parent.width
                                spacing: 4

                                Repeater {
                                    model: Agenda.week

                                    delegate: Rectangle {
                                        id: dayCell
                                        required property var modelData
                                        readonly property bool selected: modelData.time === Agenda.day
                                        readonly property bool current: modelData.time === Agenda.today

                                        width: (weekRow.width - 24) / 7
                                        height: 52
                                        radius: 14
                                        color: selected ? Theme.activeAccent : dayArea.containsMouse || current ? Theme.surfaceHover : "transparent"

                                        Behavior on color { ColorAnimation { duration: Theme.durFast } }

                                        Column {
                                            anchors.centerIn: parent
                                            spacing: 2

                                            Text {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                text: dayCell.modelData.name
                                                opacity: 0.8
                                                color: dayCell.selected ? Theme.surfaceElevated : Theme.textPrimary
                                                font.family: Theme.fontUI
                                                font.pixelSize: 10
                                            }

                                            Text {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                text: dayCell.modelData.number
                                                color: dayCell.selected ? Theme.surfaceElevated : Theme.textPrimary
                                                font.family: Theme.fontUI
                                                font.pixelSize: 14
                                                font.weight: Font.Medium
                                            }

                                            Rectangle {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                width: 4
                                                height: 4
                                                radius: 2
                                                color: !dayCell.modelData.busy ? "transparent" : dayCell.selected ? Theme.surfaceElevated : Theme.activeAccent
                                            }
                                        }

                                        MouseArea {
                                            id: dayArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: Agenda.selectedDay = dayCell.modelData.time
                                        }
                                    }
                                }
                            }

                            Item { width: 1; height: 12 }

                            AgendaNext {
                                width: parent.width
                                visible: win.next !== null
                                event: win.next
                            }

                            Item {
                                width: 1
                                height: 10
                                visible: win.next !== null && win.listed.length > 0
                            }

                            ListView {
                                width: parent.width
                                height: Math.min(contentHeight, ShellConfig.agendaRows * 44)
                                visible: win.listed.length > 0
                                model: win.listed
                                clip: true
                                boundsBehavior: Flickable.StopAtBounds
                                delegate: AgendaEvent {
                                    required property var modelData
                                    event: modelData
                                    width: ListView.view.width
                                }
                            }

                            Column {
                                width: parent.width
                                visible: Agenda.loaded && Agenda.dayEvents.length === 0
                                topPadding: 14
                                bottomPadding: 14
                                spacing: 10

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Agenda.configured ? "\u{e614}" : "\u{e878}"
                                    color: Theme.activeAccent
                                    font.family: Theme.fontIcons
                                    font.pixelSize: 30
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Agenda.configured ? "Día libre" : "Conecta tu calendario para ver tus eventos"
                                    color: Theme.textMuted
                                    font.family: Theme.fontUI
                                    font.pixelSize: 12
                                }

                                PillButton {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    visible: !Agenda.configured
                                    implicitHeight: 34
                                    fontSize: 12
                                    label: "Conectar"
                                    bg: Theme.activeAccent
                                    fg: Theme.surfaceElevated
                                    onClicked: Agenda.connect()
                                }
                            }

                            Item {
                                width: parent.width
                                height: 21

                                Rectangle {
                                    y: 8
                                    width: parent.width
                                    height: 1
                                    color: Theme.surfaceBorder
                                }
                            }

                            Row {
                                id: toggles
                                width: parent.width
                                spacing: 6
                                readonly property real cell: (width - 12) / 3

                                AgendaToggle {
                                    width: toggles.cell
                                    icon: "\u{e644}"
                                    label: "No molestar"
                                    active: NotifServer.dndEnabled
                                    onClicked: NotifServer.toggleDnd()
                                }

                                AgendaToggle {
                                    width: toggles.cell
                                    icon: "\u{f03d}"
                                    label: "Luz nocturna"
                                    active: NightLight.active
                                    onClicked: NightLight.toggle()
                                }

                                AgendaToggle {
                                    width: toggles.cell
                                    icon: "\u{efef}"
                                    label: "Cafeína"
                                    active: Caffeine.active
                                    onClicked: Caffeine.toggle()
                                }
                            }
                        }
                    }
                }
            }
        }

        component Grow: NumberAnimation {
            duration: win.shown ? Theme.durSpring : Theme.durMed
            easing.type: win.shown ? Easing.BezierSpline : Theme.easeOutCubic
            easing.bezierCurve: Theme.springCurve
        }
    }
}
