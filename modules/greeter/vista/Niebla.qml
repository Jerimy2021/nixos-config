import QtQuick

Item {
    id: n
    property url textura
    property int vuelta: 80000
    property bool inversa: false
    property bool quieta: false
    clip: false
    Row {
        id: par
        height: parent.height
        Image { source: n.textura; width: n.width; height: par.height; asynchronous: true }
        Image { source: n.textura; width: n.width; height: par.height; asynchronous: true }
        XAnimator on x {
            running: n.visible && !n.quieta && n.width > 0
            loops: Animation.Infinite
            duration: n.vuelta
            from: n.inversa ? -n.width : 0
            to: n.inversa ? 0 : -n.width
        }
    }
}
