import QtQuick
import Quickshell
import qs.services
import qs.config

Variants {
    model: Quickshell.screens

    PopoutFrame {
        id: win
        screen: modelData
        shown: UiState.audioMenuOpen
        bottomMargin: 80
        cardWidth: 300

        component Heading: Text {
            color: Theme.textMuted
            font.family: Theme.fontUI
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        component DeviceRow: Rectangle {
            id: device
            required property var node
            required property bool current
            required property string icon
            signal picked

            width: parent.width
            height: 48
            radius: 14
            color: current ? Theme.withAlpha(Theme.activeAccent, 0.2) : area.containsMouse ? Theme.surfaceHover : Theme.surfaceFaint
            Behavior on color { ColorAnimation { duration: Theme.durFast } }

            Text {
                id: symbol
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                text: device.icon
                color: device.current ? Theme.activeAccent : Theme.textPrimary
                font.family: Theme.fontIcons
                font.pixelSize: 21
            }

            Column {
                anchors.left: symbol.right
                anchors.leftMargin: 12
                anchors.right: check.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    width: parent.width
                    text: Volume.shortName(device.node)
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.textPrimary
                    font.family: Theme.fontUI
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }

                Text {
                    width: parent.width
                    text: Volume.nodeLabel(device.node)
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.textMuted
                    font.family: Theme.fontUI
                    font.pixelSize: 11
                }
            }

            Text {
                id: check
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                visible: device.current
                text: "\u{e5ca}"
                color: Theme.activeAccent
                font.family: Theme.fontIcons
                font.pixelSize: 19
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: device.picked()
            }
        }

        Heading { text: "El sonido sale por" }

        Repeater {
            model: Volume.playbackNodes

            delegate: DeviceRow {
                required property var modelData
                node: modelData
                current: Volume.sink !== null && modelData.id === Volume.sink.id
                icon: Volume.nodeIcon(modelData)
                onPicked: Volume.useSink(modelData)
            }
        }

        Item {
            width: parent.width
            height: 30

            Text {
                id: speaker
                anchors.verticalCenter: parent.verticalCenter
                text: Volume.muted ? "\u{e04f}" : "\u{e050}"
                color: Volume.muted ? Theme.textMuted : Theme.activeAccent
                font.family: Theme.fontIcons
                font.pixelSize: 21

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Volume.toggleSinkMuted()
                }
            }

            Rectangle {
                id: track
                anchors.left: speaker.right
                anchors.leftMargin: 12
                anchors.right: percent.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                height: 8
                radius: 4
                color: Theme.surfaceBorder

                Rectangle {
                    width: parent.width * Math.min(1, Volume.volume)
                    height: parent.height
                    radius: 4
                    color: Volume.muted ? Theme.textMuted : Theme.activeAccent
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -10
                    cursorShape: Qt.PointingHandCursor
                    function set(x) { Volume.setVolume(Volume.sink, (x - 10) / track.width); }
                    onPressed: mouse => set(mouse.x)
                    onPositionChanged: mouse => set(mouse.x)
                }
            }

            Text {
                id: percent
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 42
                horizontalAlignment: Text.AlignRight
                text: Math.round(Volume.volume * 100) + " %"
                color: Theme.textPrimary
                font.family: Theme.fontUI
                font.pixelSize: 12
            }
        }

        Heading {
            visible: Volume.captureNodes.length > 0
            text: "El micrófono es"
        }

        Repeater {
            model: Volume.captureNodes

            delegate: DeviceRow {
                required property var modelData
                node: modelData
                current: Volume.source !== null && modelData.id === Volume.source.id
                icon: "\u{e31d}"
                onPicked: Volume.useSource(modelData)
            }
        }
    }
}
