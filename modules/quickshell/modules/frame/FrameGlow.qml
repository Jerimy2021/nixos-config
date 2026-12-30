import QtQuick
import qs.services

Item {
    id: root

    property real radius: 25
    readonly property bool urgent: NotifServer.urgentToast

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: 3
        border.color: root.urgent ? Theme.danger : Theme.withAlpha(Theme.danger, 0)

        Behavior on border.color { ColorAnimation { duration: Theme.durSlow } }
    }

    Loader {
        anchors.fill: parent
        active: root.urgent || fade.running
        sourceComponent: Item {
            opacity: root.level

            Repeater {
                model: 16

                delegate: Rectangle {
                    required property int index
                    anchors.fill: parent
                    anchors.margins: 3 + index * 6
                    radius: Math.max(0, root.radius - 3 - index * 6)
                    color: "transparent"
                    border.width: 6
                    border.color: Theme.withAlpha(Theme.danger, 0.55 * Math.pow(1 - index / 16, 2))
                }
            }
        }
    }

    property real level: 0

    onUrgentChanged: {
        if (urgent) {
            fade.stop();
            pulse.restart();
        } else {
            pulse.stop();
            fade.restart();
        }
    }

    SequentialAnimation {
        id: pulse
        SequentialAnimation {
            loops: 3
            NumberAnimation { target: root; property: "level"; to: 1; duration: 420; easing.type: Easing.OutCubic }
            NumberAnimation { target: root; property: "level"; to: 0.45; duration: 480; easing.type: Easing.InOutQuad }
        }
    }

    NumberAnimation {
        id: fade
        target: root
        property: "level"
        to: 0
        duration: Theme.durSlow
    }
}
