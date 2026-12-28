import QtQuick

Item {
    id: b
    required property color acento
    property real t: 1
    property string icono: ""
    property string texto: ""
    property bool relleno: false
    property bool girando: false
    property bool activable: true
    property real letra: 17
    property real iconoTam: 24
    property string fuente: "Rubik"
    property color iconoColor: tinta
    readonly property color tinta: relleno ? "#0d0d16" : "#f1e6ff"
    signal pulsado()

    implicitHeight: 44 * t
    implicitWidth: texto ? fila.implicitWidth + 32 * t : height
    activeFocusOnTab: activable
    Accessible.role: Accessible.Button
    Accessible.name: texto
    Accessible.onPressAction: pulsado()
    Keys.onReturnPressed: pulsado()
    Keys.onEnterPressed: pulsado()
    Keys.onSpacePressed: pulsado()

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: b.relleno ? (h.hovered ? Qt.lighter(b.acento, 1.12) : b.acento)
                         : Qt.alpha(b.acento, h.hovered ? 0.2 : 0)
        scale: toque.pressed ? 0.96 : 1
        Behavior on color { ColorAnimation { duration: 140 } }
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }
    Rectangle {
        anchors { fill: parent; margins: -5 }
        radius: height / 2
        color: "transparent"
        border { width: 3; color: b.acento }
        visible: b.activeFocus
    }
    Row {
        id: fila
        anchors.centerIn: parent
        spacing: 8 * b.t
        Text {
            visible: b.icono !== "" && !b.girando
            anchors.verticalCenter: parent.verticalCenter
            text: b.icono
            color: b.iconoColor
            font { family: "Atmosfera Iconos"; pixelSize: b.iconoTam * b.t }
        }
        Text {
            visible: b.texto !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: b.texto
            color: b.tinta
            font { family: b.fuente; pixelSize: b.letra * b.t; weight: b.fuente === "Rubik" ? Font.Normal : Font.Medium }
        }
    }
    Rectangle {
        id: anillo
        visible: b.girando
        anchors.centerIn: parent
        width: 24 * b.t; height: width; radius: width / 2
        color: "transparent"
        border { width: 3; color: Qt.alpha(b.tinta, 0.28) }
        Item {
            anchors.fill: parent
            Rectangle { width: 6 * b.t; height: width; radius: width / 2; color: b.tinta; x: (parent.width - width) / 2; y: -width / 4 }
            RotationAnimator on rotation { from: 0; to: 360; duration: 840; loops: Animation.Infinite; running: anillo.visible }
        }
    }
    HoverHandler { id: h; cursorShape: Qt.PointingHandCursor }
    TapHandler { id: toque; gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: b.pulsado() }
}
