import QtQuick
import QtQuick.Shapes
import qs.services

Item {
    id: root

    property real value: 0
    property string text: ""
    property string label: ""
    property color accent: Theme.activeAccent
    property real thickness: 7
    property real shownValue: Math.max(0, Math.min(1, value))

    implicitWidth: 72
    implicitHeight: 94

    Behavior on shownValue { NumberAnimation { duration: Theme.durSlow; easing.type: Theme.easeOutCubic } }

    Shape {
        id: shape
        width: root.width
        height: root.width
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.surfaceBorder
            strokeWidth: root.thickness

            PathAngleArc {
                centerX: shape.width / 2
                centerY: shape.height / 2
                radiusX: (shape.width - root.thickness) / 2
                radiusY: radiusX
                startAngle: 0
                sweepAngle: 360
            }
        }

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.accent
            strokeWidth: root.thickness
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: shape.width / 2
                centerY: shape.height / 2
                radiusX: (shape.width - root.thickness) / 2
                radiusY: radiusX
                startAngle: -90
                sweepAngle: 360 * root.shownValue
            }
        }
    }

    Text {
        anchors.centerIn: shape
        text: root.text
        color: Theme.textPrimary
        font.family: Theme.fontUI
        font.pixelSize: 15
        font.weight: Font.Medium
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        text: root.label
        color: Theme.textMuted
        font.family: Theme.fontUI
        font.pixelSize: 11
    }
}
