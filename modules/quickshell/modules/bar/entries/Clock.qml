import QtQuick
import Quickshell
import qs.services

Item {
    anchors.fill: parent

    readonly property var days: ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"]

    SystemClock {
        id: now
        precision: SystemClock.Minutes
    }

    Column {
        anchors.centerIn: parent
        spacing: 7

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDateTime(now.date, "hh") + "\n" + Qt.formatDateTime(now.date, "mm")
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 15
            lineHeight: 1.1
            color: Theme.textPrimary
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 14
            height: 2
            radius: 2
            color: Theme.activeAccent
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            text: days[now.date.getDay()] + "\n" + Qt.formatDateTime(now.date, "dd")
            font.family: Theme.fontUI
            font.pixelSize: 11
            lineHeight: 1.25
            color: Theme.textMuted
        }
    }
}
