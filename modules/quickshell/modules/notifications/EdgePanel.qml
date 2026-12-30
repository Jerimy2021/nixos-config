import QtQuick
import qs.config
import qs.services
import qs.components

Item {
    id: root

    property bool shown: false
    property int rounding: pr
    property int joint: pr
    property color outline: "transparent"
    default property alias content: body.data

    readonly property int pr: Math.min(ShellConfig.borderRounding, ShellConfig.popoutRounding)
    readonly property alias reach: card.width

    Rectangle {
        id: card
        anchors.right: parent.right
        width: root.shown ? root.width : 0
        height: parent.height
        topLeftRadius: root.rounding
        bottomLeftRadius: root.rounding
        color: Theme.surface
        clip: true

        Behavior on width {
            NumberAnimation {
                duration: root.shown ? Theme.durSpring : Theme.durMed
                easing.type: root.shown ? Easing.BezierSpline : Theme.easeOutCubic
                easing.bezierCurve: Theme.springCurve
            }
        }

        MouseArea { anchors.fill: parent }

        Rectangle {
            width: parent.width + root.rounding
            height: parent.height
            radius: root.rounding
            color: "transparent"
            border.width: 2
            border.color: root.outline
        }

        Item {
            id: body
            width: root.width
            height: root.height
        }
    }

    ConcaveCorner {
        x: root.width - size
        y: -size
        size: root.joint
        visible: card.width > size
        fillColor: Theme.surface
        corner: "tl"
    }

    ConcaveCorner {
        x: root.width - size
        y: root.height
        size: root.joint
        visible: card.width > size
        fillColor: Theme.surface
        corner: "bl"
    }
}
