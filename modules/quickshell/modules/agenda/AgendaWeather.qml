import QtQuick
import qs.services

Rectangle {
    id: root

    property bool editing: false
    signal closed

    visible: Weather.available || Weather.enabled
    width: editing ? 200 : content.implicitWidth + 20
    height: 30
    radius: height / 2
    color: area.containsMouse && !editing ? Theme.withAlpha(Theme.activeAccent, 0.2) : Theme.surfaceHover

    Behavior on width { NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeOutCubic } }
    Behavior on color { ColorAnimation { duration: Theme.durFast } }

    function edit() {
        input.text = "";
        Weather.notFound = false;
        root.editing = true;
        input.forceActiveFocus();
    }

    function close() {
        if (!root.editing) return;
        root.editing = false;
        root.closed();
    }

    Connections {
        target: Weather
        function onPlaced() { root.close(); }
    }

    Row {
        id: content
        anchors.centerIn: parent
        visible: !root.editing
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Weather.available ? Weather.icon : "\u{e0c8}"
            color: Theme.activeAccent
            font.family: Theme.fontIcons
            font.pixelSize: 18
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Weather.available ? Weather.temperature + "° · " + Weather.place : "Sin clima"
            textFormat: Text.PlainText
            color: Theme.textPrimary
            font.family: Theme.fontUI
            font.pixelSize: 12
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: !root.editing
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.edit()
    }

    TextInput {
        id: input
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 14
        anchors.verticalCenter: parent.verticalCenter
        visible: root.editing
        color: Weather.notFound ? Theme.danger : Theme.textPrimary
        selectionColor: Theme.activeAccent
        font.family: Theme.fontUI
        font.pixelSize: 12
        clip: true
        onTextEdited: Weather.notFound = false
        onAccepted: Weather.search(text)
        Keys.onEscapePressed: root.close()

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text.length === 0
            text: "Ciudad, o vacío = automático"
            color: Theme.textMuted
            font: input.font
        }
    }
}
