import QtQuick
import qs.services

GridView {
    id: root

    readonly property int columns: Math.max(1, Math.floor(width / 52))

    model: Launcher.results
    currentIndex: Launcher.selected
    cellWidth: width / columns
    cellHeight: 52
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: Theme.durFast

    highlight: Rectangle {
        radius: 14
        color: Theme.withAlpha(Launcher.accent, 0.22)
    }

    delegate: Item {
        id: cell
        required property var modelData
        required property int index

        width: root.cellWidth
        height: root.cellHeight

        Text {
            anchors.centerIn: parent
            text: cell.modelData.emoji || ""
            font.family: "Noto Color Emoji"
            font.pixelSize: 26
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: Launcher.selected = cell.index
            onClicked: Launcher.activate(cell.index)
        }
    }
}
