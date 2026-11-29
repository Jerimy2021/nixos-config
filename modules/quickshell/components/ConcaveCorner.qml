import QtQuick
import QtQuick.Shapes

Shape {
    id: root

    property real size: 22
    property color fillColor: "black"
    property string corner: "tl"

    implicitWidth: size
    implicitHeight: size
    preferredRendererType: Shape.CurveRenderer

    readonly property var spec: ({
        tl: { start: [size, 0], l1: [size, size], l2: [0, size], cx: 0, cy: 0, a0: 90, sweep: -90 },
        tr: { start: [0, 0], l1: [0, size], l2: [size, size], cx: size, cy: 0, a0: 90, sweep: 90 },
        bl: { start: [0, 0], l1: [size, 0], l2: [size, size], cx: 0, cy: size, a0: 0, sweep: -90 },
        br: { start: [size, 0], l1: [0, 0], l2: [0, size], cx: size, cy: size, a0: 180, sweep: 90 }
    }[corner])

    ShapePath {
        fillColor: root.fillColor
        strokeWidth: -1

        startX: root.spec.start[0]
        startY: root.spec.start[1]

        PathLine { x: root.spec.l1[0]; y: root.spec.l1[1] }
        PathLine { x: root.spec.l2[0]; y: root.spec.l2[1] }
        PathAngleArc {
            centerX: root.spec.cx
            centerY: root.spec.cy
            radiusX: root.size
            radiusY: root.size
            startAngle: root.spec.a0
            sweepAngle: root.spec.sweep
        }
    }
}
