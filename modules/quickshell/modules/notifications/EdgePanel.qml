import QtQuick
import qs.config
import qs.services
import qs.components

Item {
    id: root

    property bool shown: false
    property int rounding: pr
    default property alias content: body.data

    readonly property int pr: Math.min(ShellConfig.borderRounding, ShellConfig.popoutRounding)

    opacity: shown ? 1 : 0
    transform: Translate {
        x: root.shown ? 0 : 40
        Behavior on x { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }
    }

    Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOutCubic } }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.rounding
        bottomLeftRadius: root.rounding
        color: Theme.surface

        MouseArea { anchors.fill: parent }
    }

    ConcaveCorner {
        x: root.width - root.pr
        y: -root.pr
        size: root.pr
        fillColor: Theme.surface
        corner: "tl"
    }

    ConcaveCorner {
        x: root.width - root.pr
        y: root.height
        size: root.pr
        fillColor: Theme.surface
        corner: "bl"
    }

    Item {
        id: body
        anchors.fill: parent
    }
}
