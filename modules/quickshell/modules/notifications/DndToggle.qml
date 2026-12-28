import QtQuick
import qs.services

Rectangle {
    id: root

    readonly property var durations: [
        { label: "30 min", ms: 1800000 },
        { label: "1 h", ms: 3600000 },
        { label: "2 h", ms: 7200000 },
        { label: "Sin límite", ms: 0 }
    ]

    height: NotifServer.dndEnabled ? column.implicitHeight + 20 : 0
    visible: height > 0
    radius: 12
    color: Theme.withAlpha(Theme.activeAccent, 0.16)
    clip: true

    Behavior on height { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }

    Column {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 10
        spacing: 8

        Row {
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "\u{e1f9}"
                color: Theme.activeAccent
                font.family: Theme.fontIcons
                font.pixelSize: 16
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Llegan aquí en silencio, sin avisos"
                color: Theme.activeAccent
                font.family: Theme.fontUI
                font.pixelSize: 11
            }
        }

        Row {
            spacing: 6

            Repeater {
                model: root.durations

                delegate: PillButton {
                    required property var modelData
                    readonly property bool selected: NotifServer.dndDuration === modelData.ms
                    implicitHeight: 24
                    label: modelData.label
                    bg: selected ? Theme.activeAccent : Theme.surface
                    fg: selected ? Theme.surfaceElevated : Theme.textPrimary
                    onClicked: NotifServer.enableDnd(modelData.ms)
                }
            }
        }
    }
}
