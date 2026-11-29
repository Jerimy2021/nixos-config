import QtQuick
import qs.services

Item {
    id: root
    implicitWidth: 28
    implicitHeight: pill.height

    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        width: 28
        height: column.implicitHeight + 18
        radius: width / 2
        color: Theme.surface

        Column {
            id: column
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            spacing: 7

            Repeater {
                model: 9

                delegate: Rectangle {
                    id: dot
                    required property int index
                    readonly property int wsId: index + 1
                    readonly property bool isActive: Hypr.activeId === wsId
                    readonly property bool isOccupied: Hypr.occupiedIds().indexOf(wsId) !== -1

                    width: 8
                    height: isActive ? 26 : 8
                    radius: 4
                    color: isActive ? Theme.activeAccent : (isOccupied ? Theme.textMuted : Qt.rgba(1, 1, 1, 0.12))

                    Behavior on height { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutBack } }
                    Behavior on color { ColorAnimation { duration: Theme.durMed } }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hypr.focusWorkspace(dot.wsId)
                    }
                }
            }
        }
    }

    Connections {
        target: Hypr
        function onActiveIdChanged() { refreshTimer.restart(); }
    }

    Timer {
        id: refreshTimer
        interval: 16
        onTriggered: {}
    }
}
