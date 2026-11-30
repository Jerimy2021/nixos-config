import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components

PanelWindow {
    id: win

    required property var modelData
    required property bool shown
    property real bottomMargin: 100
    property real cardWidth: 280
    default property alias content: contentColumn.data

    anchors {
        top: true
        left: true
        bottom: true
    }
    implicitWidth: ShellConfig.barWidth + cardWidth + 40
    color: "transparent"
    exclusiveZone: 0
    visible: shown || hideDelay.running
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    readonly property int pr: Math.min(ShellConfig.borderRounding, 22)
    readonly property real cardHeight: Math.min(win.height - 40, contentColumn.implicitHeight + 32)
    readonly property real cardTop: Math.max(win.pr, win.height - bottomMargin - cardHeight)

    onShownChanged: if (!shown) hideDelay.restart()

    Timer {
        id: hideDelay
        interval: Theme.durMed + 30
    }

    MouseArea {
        anchors.fill: parent
        enabled: win.shown
        onClicked: UiState.closeAll()
    }

    Rectangle {
        id: card
        x: ShellConfig.barWidth
        y: win.cardTop
        width: win.cardWidth
        height: win.cardHeight
        topLeftRadius: 0
        bottomLeftRadius: 0
        topRightRadius: win.pr
        bottomRightRadius: win.pr
        color: Theme.surface
        clip: true

        opacity: win.shown ? 1 : 0
        scale: win.shown ? 1 : 0.95
        transformOrigin: Item.Left

        Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutBack } }
        Behavior on height { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
        Behavior on color { ColorAnimation { duration: Theme.durSlow } }

        MouseArea { anchors.fill: parent }

        Column {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 16
            spacing: 10
        }
    }

    ConcaveCorner {
        x: ShellConfig.barWidth
        y: win.cardTop - win.pr
        size: win.pr
        fillColor: Theme.surface
        corner: "tr"
        visible: win.shown
    }
    ConcaveCorner {
        x: ShellConfig.barWidth
        y: win.cardTop + win.cardHeight
        size: win.pr
        fillColor: Theme.surface
        corner: "br"
        visible: win.shown
    }

    mask: Region {
        Region { x: card.x; y: card.y; width: card.width; height: card.height }
        Region { x: card.x; y: win.cardTop - win.pr; width: win.pr; height: win.pr }
        Region { x: card.x; y: win.cardTop + win.cardHeight; width: win.pr; height: win.pr }
    }
}
