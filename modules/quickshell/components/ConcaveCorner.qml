import QtQuick
import QtQuick.Shapes

// Mosaico de size x size que rellena un cuadrado con `fillColor` menos un
// cuarto de círculo de radio `size` centrado en una de las 4 esquinas
// (`corner`) — usado para "soldar" un popout/pestaña al marco con una
// transición cóncava (Hito 006), sin depender de ningún plugin nativo. El
// proyecto de referencia real (caelestia-dots/shell) resuelve el mismo
// efecto con un material de scene graph en C++ (BlobInvertedRect, ver
// NIXOS_ARCHITECTURE_HITO_006.md §4) — acá se logra con QtQuick.Shapes
// puro, verificado en vivo (spike Fase 0.5, mismo documento §11): curva
// limpia, sin artefactos de aliasing, en las 4 orientaciones.
//
// Para que la unión se lea como una sola superficie (sin costura), quien
// use este componente junto a un panel vecino debe pintarlos con el mismo
// `fillColor` exacto y SIN borde/stroke propio en el lado que se tocan —
// cualquier borde ahí dibuja una línea recta que rompe la ilusión de
// continuidad (lección del spike, ver ronda de feedback en el mismo §11).
Shape {
    id: root

    property real size: 22
    property color fillColor: "black"
    property string corner: "tl" // "tl" | "tr" | "bl" | "br"

    implicitWidth: size
    implicitHeight: size
    preferredRendererType: Shape.CurveRenderer

    // Geometría (ángulos: 0°=Este, 90°=Sur, 180°=Oeste, 270°/-90°=Norte,
    // creciente en sentido horario — misma convención que PowerMenu.qml):
    // el camino va desde un punto de tangencia, por los 2 lados rectos que
    // pasan por la esquina OPUESTA al agujero, y cierra con un arco de 90°
    // entre los 2 puntos de tangencia, centrado en la esquina del agujero.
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
