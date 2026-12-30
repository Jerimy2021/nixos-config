import QtQuick
import qs.config
import qs.services

EdgePanel {
    id: root

    required property var toast
    property bool opened: false
    property bool closing: false
    property real progress: 1

    readonly property var actions: closing ? [] : NotifServer.visibleActions(toast.source)

    width: ShellConfig.toastWidth - ShellConfig.borderThickness
    height: content.implicitHeight + 28
    joint: 12
    shown: opened && !closing
    outline: toast.sticky ? Theme.danger : "transparent"

    Component.onCompleted: opened = true

    Connections {
        target: NotifServer
        function onToastClosed(key) { if (key === root.toast.key) root.closing = true; }
    }

    Timer {
        interval: Theme.durMed + 40
        running: root.closing
        onTriggered: NotifServer.dropToast(root.toast.key)
    }

    NumberAnimation {
        target: root
        property: "progress"
        from: 1
        to: 0
        duration: ShellConfig.toastTimeout
        running: !root.toast.sticky && !root.closing
        paused: running && hover.hovered
        onFinished: NotifServer.closeToast(root.toast.key)
    }

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: UiState.toggleNotifCenter()
    }

    Column {
        id: content
        x: 14
        y: 14
        width: parent.width - 28
        spacing: 10

        Row {
            width: parent.width
            spacing: 12

            Rectangle {
                id: badge
                width: 38
                height: 38
                radius: 12
                color: Theme.surfaceHover

                Text {
                    anchors.centerIn: parent
                    text: root.toast.sticky ? "\u{e645}" : root.toast.style.icon
                    color: root.toast.sticky ? Theme.danger : root.toast.style.color
                    font.family: Theme.fontIcons
                    font.pixelSize: 20
                }
            }

            Column {
                width: parent.width - badge.width - parent.spacing
                spacing: 2

                Text {
                    width: parent.width
                    text: root.toast.app + " · ahora"
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.fontUI
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: root.toast.title
                    textFormat: Text.PlainText
                    color: Theme.textPrimary
                    font.family: Theme.fontUI
                    font.pixelSize: 14
                    font.weight: Font.Medium
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    visible: text.length > 0
                    text: root.toast.body
                    textFormat: Text.StyledText
                    color: Theme.textMuted
                    font.family: Theme.fontUI
                    font.pixelSize: 12
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                }
            }
        }

        Row {
            x: 50
            spacing: 6

            Repeater {
                model: root.actions

                delegate: PillButton {
                    required property var modelData
                    required property int index
                    implicitHeight: 30
                    fontSize: 12
                    label: modelData.text
                    bg: index === 0 && !root.toast.sticky ? Theme.activeAccent : Theme.surfaceHover
                    fg: index === 0 && !root.toast.sticky ? Theme.textOnAccent : Theme.textPrimary
                    onClicked: {
                        modelData.invoke();
                        NotifServer.closeToast(root.toast.key);
                    }
                }
            }

            PillButton {
                implicitHeight: 30
                fontSize: 12
                label: root.toast.sticky ? "Entendido" : "Ocultar"
                bg: root.toast.sticky ? Theme.danger : Theme.surfaceHover
                fg: root.toast.sticky ? Theme.textOnDanger : Theme.textPrimary
                onClicked: root.toast.sticky ? NotifServer.attend(root.toast.key) : NotifServer.closeToast(root.toast.key)
            }
        }

        Rectangle {
            width: parent.width
            height: 3
            radius: 2
            visible: !root.toast.sticky
            color: Theme.surfaceHover

            Rectangle {
                width: parent.width * root.progress
                height: parent.height
                radius: parent.radius
                color: root.toast.style.color
            }
        }
    }
}
