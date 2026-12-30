import QtQuick
import Quickshell
import qs.services
import qs.modules.notifications

Rectangle {
    id: root

    property int offset: 0
    readonly property date first: new Date(clock.date.getFullYear(), clock.date.getMonth() + offset, 1)
    readonly property int lead: (first.getDay() + 6) % 7
    readonly property int count: new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate()

    radius: 20
    color: Theme.surfaceHover

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        id: time
        anchors.horizontalCenter: parent.horizontalCenter
        y: 12
        text: Qt.formatTime(clock.date, "HH:mm")
        color: Theme.activeAccent
        font.family: Theme.fontUI
        font.pixelSize: 62
        font.weight: Font.DemiBold
        font.letterSpacing: -2
    }

    Item {
        id: header
        anchors.top: time.bottom
        anchors.topMargin: 6
        x: 14
        width: parent.width - 28
        height: 28

        Text {
            anchors.verticalCenter: parent.verticalCenter
            x: 6
            text: {
                var month = root.first.toLocaleDateString(Agenda.locale, "MMMM yyyy");
                return month.charAt(0).toUpperCase() + month.slice(1);
            }
            color: Theme.textPrimary
            font.family: Theme.fontUI
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            RoundButton {
                icon: "\u{e5cb}"
                iconSize: 18
                onClicked: root.offset--
            }

            RoundButton {
                icon: "\u{e5cc}"
                iconSize: 18
                onClicked: root.offset++
            }
        }
    }

    Grid {
        id: grid
        anchors.top: header.bottom
        anchors.topMargin: 6
        x: 14
        columns: 7
        readonly property real cell: (root.width - 28) / 7

        Repeater {
            model: ["L", "M", "X", "J", "V", "S", "D"]

            delegate: Text {
                required property string modelData
                width: grid.cell
                height: 22
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: Theme.textMuted
                font.family: Theme.fontUI
                font.pixelSize: 11
            }
        }

        Repeater {
            model: root.lead + root.count

            delegate: Item {
                id: cell
                required property int index
                readonly property int number: index - root.lead + 1
                readonly property double time: new Date(root.first.getFullYear(), root.first.getMonth(), number).getTime()
                readonly property bool current: time === Agenda.today
                readonly property bool selected: time === Agenda.day

                width: grid.cell
                height: 32

                Rectangle {
                    anchors.centerIn: parent
                    width: 30
                    height: 30
                    radius: 11
                    visible: cell.number > 0
                    color: cell.current ? Theme.activeAccent : cell.selected || area.containsMouse ? Theme.surfaceHover : "transparent"
                    border.width: cell.selected && !cell.current ? 1 : 0
                    border.color: Theme.activeAccent

                    Text {
                        anchors.centerIn: parent
                        text: cell.number
                        color: cell.current ? Theme.textOnAccent : Theme.textPrimary
                        font.family: Theme.fontUI
                        font.pixelSize: 12
                        font.weight: cell.current ? Font.DemiBold : Font.Normal
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Agenda.selectedDay = cell.time
                    }
                }
            }
        }
    }
}
