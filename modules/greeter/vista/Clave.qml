import QtQuick

Item {
    id: c
    required property color acento
    required property string estado
    property real t: 1
    property bool visibleClave: false
    property alias texto: entrada.text
    property alias entrada: entrada
    readonly property color error: "#ff6b8b"
    readonly property bool mal: estado === "error"
    readonly property bool ocupado: estado === "verificando"
    signal enviar()
    signal editado()

    implicitHeight: 66 * t

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.rgba(13 / 255, 13 / 255, 22 / 255, 0.91)
        border {
            width: c.mal || entrada.activeFocus ? 2.5 : 2
            color: c.mal ? c.error : entrada.activeFocus ? c.acento : "#46435c"
        }
        Behavior on border.color { ColorAnimation { duration: 240 } }
    }
    Text {
        id: candado
        anchors { left: parent.left; leftMargin: 24 * c.t; verticalCenter: parent.verticalCenter }
        text: "lock"
        color: "#b8aecf"
        font { family: "Atmosfera Iconos"; pixelSize: 26 * c.t }
    }
    TextMetrics { id: ancho; font: molde.font; text: "0" }
    Text { id: molde; visible: false; font { family: "JetBrainsMono Nerd Font"; pixelSize: 25 * c.t; weight: Font.Medium } }

    Item {
        id: caja
        clip: true
        anchors { left: candado.right; leftMargin: 14 * c.t; right: ver.left; rightMargin: 10 * c.t; top: parent.top; bottom: parent.bottom }
        readonly property real paso: c.visibleClave ? ancho.advanceWidth : 22 * c.t
        readonly property real cursorX: entrada.cursorPosition * paso

        TextInput {
            id: entrada
            anchors.fill: parent
            opacity: 0
            focus: true
            activeFocusOnTab: true
            readOnly: c.ocupado
            echoMode: c.visibleClave ? TextInput.Normal : TextInput.Password
            passwordMaskDelay: 0
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
            maximumLength: 256
            Accessible.name: "Contraseña"
            onTextEdited: c.editado()
            onAccepted: c.enviar()
        }
        Text {
            visible: entrada.length === 0
            anchors { left: parent.left; leftMargin: 10 * c.t; verticalCenter: parent.verticalCenter }
            text: "Contraseña"
            color: "#b8aecf"
            font { family: "Rubik"; pixelSize: 20 * c.t }
        }
        Item {
            id: tira
            height: parent.height
            x: Math.min(0, caja.width - 14 * c.t - caja.cursorX)

            Rectangle {
                visible: entrada.selectionEnd > entrada.selectionStart
                x: entrada.selectionStart * caja.paso - 3 * c.t
                width: (entrada.selectionEnd - entrada.selectionStart) * caja.paso + 2 * c.t
                height: 34 * c.t
                anchors.verticalCenter: parent.verticalCenter
                radius: 8 * c.t
                color: Qt.alpha(c.acento, 0.38)
            }
            Repeater {
                model: entrada.length
                Item {
                    id: letra
                    required property int index
                    x: index * caja.paso
                    width: caja.paso
                    height: tira.height
                    property real salto: 0

                    Rectangle {
                        visible: !c.visibleClave
                        width: 13 * c.t; height: width; radius: width / 2
                        y: (parent.height - height) / 2 + letra.salto
                        color: c.mal ? c.error : c.ocupado ? c.acento : "#f1e6ff"
                        Behavior on color { ColorAnimation { duration: 140 } }
                    }
                    Text {
                        visible: c.visibleClave
                        anchors.verticalCenter: parent.verticalCenter
                        text: c.visibleClave ? entrada.text.charAt(letra.index) : ""
                        textFormat: Text.PlainText
                        color: c.mal ? c.error : "#f1e6ff"
                        font: molde.font
                    }
                    NumberAnimation on scale { from: 0.2; to: 1; duration: 240; easing.type: Easing.OutBack }
                    SequentialAnimation {
                        running: c.ocupado
                        loops: Animation.Infinite
                        onStopped: letra.salto = 0
                        PauseAnimation { duration: Math.min(letra.index, 12) * 60 }
                        NumberAnimation { target: letra; property: "salto"; to: -9 * c.t; duration: 240; easing.type: Easing.OutQuad }
                        NumberAnimation { target: letra; property: "salto"; to: 0; duration: 240; easing.type: Easing.InQuad }
                        PauseAnimation { duration: 240 + (12 - Math.min(letra.index, 12)) * 60 }
                    }
                }
            }
            Rectangle {
                visible: entrada.activeFocus && !c.ocupado && entrada.length > 0
                x: caja.cursorX - 4 * c.t
                width: 2.5; height: 28 * c.t; radius: 1
                anchors.verticalCenter: parent.verticalCenter
                color: c.acento
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    running: entrada.activeFocus
                    PropertyAction { value: 1 } PauseAnimation { duration: 550 }
                    PropertyAction { value: 0 } PauseAnimation { duration: 550 }
                }
            }
        }
    }
    Boton {
        id: ver
        anchors { right: ir.left; rightMargin: 8 * c.t; verticalCenter: parent.verticalCenter }
        acento: c.acento; t: c.t
        height: 48 * c.t; width: height
        iconoTam: 26
        icono: c.visibleClave ? "visibility_off" : "visibility"
        Accessible.name: c.visibleClave ? "Ocultar contraseña" : "Mostrar contraseña"
        onPulsado: { c.visibleClave = !c.visibleClave; entrada.forceActiveFocus() }
    }
    Boton {
        id: ir
        anchors { right: parent.right; rightMargin: 9 * c.t; verticalCenter: parent.verticalCenter }
        acento: c.acento; t: c.t
        height: 48 * c.t; width: height
        iconoTam: 26
        relleno: true
        icono: "arrow_forward"
        girando: c.ocupado
        Accessible.name: "Entrar"
        onPulsado: c.enviar()
    }
}
