import QtQuick
import Quickshell
import qs.services
import qs.components

Item {
    id: root
    implicitWidth: 28
    implicitHeight: pill.height

    function originOf(id) {
        var window = root.QsWindow.window;
        if (!window || !window.screen) return "0.5,0.5";
        var index = Math.max(0, Math.min(8, id - 1));
        var at = column.mapToItem(null, column.width / 2, index * 15 + 13);
        return (at.x / window.screen.width).toFixed(4) + "," + (1 - at.y / window.screen.height).toFixed(4);
    }

    Component.onCompleted: WorkspaceSync.dots = root
    Component.onDestruction: if (WorkspaceSync.dots === root) WorkspaceSync.dots = null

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

                    Behavior on height { SpringAnim {} }
                    Behavior on color { ColorAnimation { duration: Theme.durMed } }

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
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
