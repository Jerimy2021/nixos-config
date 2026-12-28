import QtQuick
import Quickshell
import qs.services

ListView {
    id: root

    model: Launcher.results
    currentIndex: Launcher.selected
    spacing: 2
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: Theme.durFast
    highlightResizeDuration: 0

    highlight: Rectangle {
        radius: 14
        color: Theme.withAlpha(Launcher.accent, 0.18)
    }

    delegate: Item {
        id: row
        required property var modelData
        required property int index
        readonly property bool selected: index === Launcher.selected
        readonly property string imageSource: modelData.image ? Quickshell.iconPath(modelData.image, true) : ""

        width: root.width
        height: 50

        Rectangle {
            id: badge
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 34
            radius: 10
            color: row.selected && row.imageSource === "" ? Launcher.accent : Theme.surfaceHover

            Image {
                anchors.centerIn: parent
                visible: row.imageSource !== ""
                source: row.imageSource
                width: 24
                height: 24
                sourceSize.width: 48
                sourceSize.height: 48
                asynchronous: true
            }

            Text {
                anchors.centerIn: parent
                visible: row.imageSource === ""
                text: row.modelData.icon || ""
                color: row.selected ? Theme.surfaceElevated : Theme.textPrimary
                font.family: Theme.fontIcons
                font.pixelSize: 19
            }
        }

        Column {
            anchors.left: badge.right
            anchors.leftMargin: 12
            anchors.right: extras.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter

            Text {
                width: parent.width
                text: row.modelData.title
                textFormat: Text.PlainText
                color: Theme.textPrimary
                font.family: Theme.fontUI
                font.pixelSize: 13
                font.weight: Font.Medium
                maximumLineCount: 1
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                visible: text.length > 0
                text: row.modelData.sub || ""
                textFormat: Text.PlainText
                color: Theme.textMuted
                font.family: row.modelData.mono ? "JetBrainsMono Nerd Font" : Theme.fontUI
                font.pixelSize: 11
                maximumLineCount: 1
                elide: Text.ElideRight
            }
        }

        Row {
            id: extras
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                visible: !!row.modelData.kbd
                width: keys.implicitWidth + 16
                height: 22
                radius: 8
                color: Theme.surfaceHover

                Text {
                    id: keys
                    anchors.centerIn: parent
                    text: row.modelData.kbd || ""
                    textFormat: Text.PlainText
                    color: Theme.textPrimary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: row.selected && !!row.modelData.run
                text: "\u{e31b}"
                color: Launcher.accent
                font.family: Theme.fontIcons
                font.pixelSize: 18
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: Launcher.selected = row.index
            onClicked: Launcher.activate(row.index)
        }
    }
}
