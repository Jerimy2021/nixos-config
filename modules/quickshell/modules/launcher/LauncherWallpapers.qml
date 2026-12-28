import QtQuick
import Quickshell.Widgets
import qs.services

ListView {
    id: root

    orientation: ListView.Horizontal
    model: Launcher.results
    currentIndex: Launcher.selected
    spacing: 10
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: Theme.durMed

    delegate: Item {
        id: card
        required property var modelData
        required property int index
        readonly property bool selected: index === Launcher.selected
        readonly property bool current: modelData.path === WorkspaceSync.wallpaperFor(Hypr.activeId)

        width: 108
        height: root.height

        Rectangle {
            id: ring
            y: card.selected ? 4 : 12
            width: parent.width
            height: 74
            radius: 14
            color: "transparent"
            border.width: card.current || card.selected ? 2 : 0
            border.color: card.selected ? Launcher.accent : Theme.textMuted

            Behavior on y { NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeOutBack } }

            ClippingRectangle {
                anchors.fill: parent
                anchors.margins: 4
                radius: 10
                color: Theme.surfaceHover

                Image {
                    anchors.fill: parent
                    source: "file://" + card.modelData.path
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: 216
                }
            }
        }

        Text {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 4
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: (card.current ? "✓ " : "") + card.modelData.name
            textFormat: Text.PlainText
            color: card.selected ? Launcher.accent : Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            elide: Text.ElideRight
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: Launcher.selected = card.index
            onClicked: Launcher.activate(card.index)
        }
    }
}
