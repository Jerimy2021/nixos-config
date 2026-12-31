import QtQuick
import QtQuick.Effects
import "../ajustes.js" as Ajustes

FocusScope {
    id: p

    required property var escena
    required property string clima
    property string usuario: "[Usuario]"
    property string foto: ""
    property bool bloqueo: false
    property bool ahorro: false
    property string distribucion: ""
    property bool mayus: false
    property int bateria: -1
    property bool cargando: false
    property string huella: ""

    property string estado: "reposo"
    property string aviso: ""
    readonly property bool activa: ["escribiendo", "verificando", "error"].includes(estado)
    readonly property bool noche: clima === "estrellas"
    readonly property bool oscuro: noche || !escena.claro
    readonly property color base: escena.acento
    readonly property color acento: Ajustes.vivo(base)
    readonly property color tinta: oscuro ? "#f1e6ff" : "#15121f"
    readonly property color superficie: Qt.rgba(13 / 255, 13 / 255, 22 / 255, 0.91)
    readonly property real u: Math.min(width / 1920, height / 1080) || 1
    readonly property real t: Math.max(u, 0.86)
    readonly property int largo: ahorro ? 0 : 420
    readonly property color tonoHuella: huella === "mal" ? "#ff6b8b" : acento
    readonly property string textoHuella: ({
        lista: "Pon el dedo en el lector",
        mal: "Huella no reconocida",
        agotada: "Usa tu contraseña"
    })[huella] || ""

    signal enviada(string clave)
    signal energia(string accion)
    signal cambiarDistribucion()
    signal despierta()
    signal entradaLista()

    function acepta() { if (estado !== "entrada") { confirma.accion = ""; estado = "entrada"; clave.texto = ""; fin.start() } }
    function rechaza(texto) { if (estado === "verificando") { aviso = texto || "Contraseña incorrecta"; estado = "error"; limpia.restart() } }
    function duerme() { clave.texto = ""; clave.visibleClave = false; aviso = ""; confirma.accion = ""; estado = "reposo"; clave.entrada.forceActiveFocus() }
    function abre() { if (estado === "reposo") { estado = "escribiendo"; clave.entrada.forceActiveFocus(); despierta() } }
    function envia() {
        if (estado === "verificando" || estado === "entrada") return
        if (estado === "reposo") { abre(); return }
        if (!clave.texto) { aviso = "Escribe tu contraseña"; estado = "error"; return }
        clave.visibleClave = false
        aviso = ""
        estado = "verificando"
        enviada(clave.texto)
    }

    focus: true
    Component.onCompleted: clave.entrada.forceActiveFocus()

    Timer { id: fin; interval: p.ahorro ? 160 : 660; onTriggered: p.entradaLista() }
    Timer { id: limpia; interval: 620; onTriggered: clave.texto = "" }
    Timer {
        interval: 60000
        running: p.estado === "escribiendo" || p.estado === "error"
        onTriggered: p.duerme()
        property string pulso: clave.texto
        onPulsoChanged: if (running) restart()
    }

    Keys.priority: Keys.BeforeItem
    Keys.onPressed: e => {
        if (p.estado === "entrada") { e.accepted = true; return }
        if (e.key === Qt.Key_Escape) { if (p.estado !== "verificando") p.duerme(); e.accepted = true; return }
        const imprime = e.text.length > 0 && e.text.charCodeAt(0) >= 32 && e.text.charCodeAt(0) !== 127
                        && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
        if (p.estado === "reposo") {
            if ([Qt.Key_Shift, Qt.Key_CapsLock, Qt.Key_Control, Qt.Key_Alt, Qt.Key_AltGr, Qt.Key_Meta].includes(e.key)) return
            const primera = !imprime || e.text === " "
            p.abre()
            if (primera) e.accepted = true
        } else if (imprime && e.text !== " " && !clave.entrada.activeFocus && p.estado !== "verificando") {
            clave.entrada.forceActiveFocus()
            clave.entrada.insert(clave.entrada.length, e.text)
            clave.editado()
            e.accepted = true
        }
    }

    Rectangle { anchors.fill: parent; color: "#0d0d16" }
    Image {
        id: fondo
        anchors.fill: parent
        source: p.escena.fuente
        sourceSize: Qt.size(Math.max(1, p.width), 0)
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }
    Rectangle {
        anchors.fill: parent
        opacity: p.estado === "entrada" ? 0 : p.escena.claro ? (p.noche ? 1 : 0) : (p.noche ? 0.5 : 0.42)
        visible: opacity > 0
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(10 / 255, 10 / 255, 20 / 255, 0.9) }
            GradientStop { position: 0.6; color: Qt.rgba(13 / 255, 13 / 255, 26 / 255, 0.72) }
            GradientStop { position: 1; color: Qt.rgba(13 / 255, 13 / 255, 26 / 255, 0.55) }
        }
        Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
    }
    Item {
        id: brumas
        anchors.fill: parent
        opacity: p.noche ? 0.28 : p.escena.claro ? 1 : 0.5
        Niebla {
            textura: Qt.resolvedUrl("../recursos/niebla-1.png")
            width: parent.width; height: parent.height * 0.58
            y: parent.height * (p.estado === "entrada" ? 0.08 : 0.22)
            vuelta: 80000; quieta: p.ahorro
            opacity: p.estado === "entrada" ? 0 : p.activa ? 0.8 : 0.62
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: p.largo; easing.type: Easing.OutExpo } }
        }
    }
    Clima { anchors.fill: parent; clima: p.clima; escena: p.escena; estado: p.estado; ahorro: p.ahorro; u: p.u }
    Item {
        anchors.fill: parent
        opacity: brumas.opacity
        Niebla {
            textura: Qt.resolvedUrl("../recursos/niebla-2.png")
            width: parent.width; height: parent.height * 0.62
            y: parent.height * (p.estado === "entrada" ? 0.7 : p.estado === "verificando" ? 0.4 : p.activa ? 0.46 : 0.54)
            vuelta: 52000; inversa: true; quieta: p.ahorro
            opacity: p.estado === "entrada" ? 0 : p.activa ? 0.92 : 0.35
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: p.largo; easing.type: Easing.OutExpo } }
        }
    }

    TapHandler { onTapped: p.estado === "reposo" ? p.abre() : clave.entrada.forceActiveFocus() }

    Rectangle {
        anchors { fill: parent; margins: -30 }
        radius: 65
        color: "transparent"
        border { width: 40; color: p.superficie }
        opacity: p.estado === "entrada" ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
    }

    Column {
        id: reloj
        property date ahora: new Date()
        x: 322 * p.u
        y: (p.estado === "entrada" ? -6 : 52) * p.u
        spacing: -14 * p.u
        transformOrigin: Item.TopLeft
        scale: p.estado === "entrada" ? 0.8 : p.activa ? 0.9 : 1
        opacity: p.estado === "entrada" ? 0 : 1
        Behavior on scale { NumberAnimation { duration: p.largo; easing.type: Easing.OutExpo } }
        Behavior on y { NumberAnimation { duration: p.largo; easing.type: Easing.OutExpo } }
        Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

        Timer {
            interval: 60000 - (reloj.ahora.getSeconds() * 1000 + reloj.ahora.getMilliseconds()) + 20
            running: true; repeat: true
            onTriggered: reloj.ahora = new Date()
        }
        Text {
            readonly property string largo: reloj.ahora.toLocaleDateString(Qt.locale("es"), "dddd, d 'de' MMMM")
            text: largo.charAt(0).toUpperCase() + largo.slice(1)
            color: p.tinta
            font { family: "Rubik"; pixelSize: 34 * p.t; weight: Font.Medium }
        }
        Text {
            text: Qt.formatTime(reloj.ahora, "HH:mm")
            color: p.tinta
            x: -8 * p.u
            font { family: "Rubik"; pixelSize: 256 * p.u; weight: Font.Medium; letterSpacing: -11 * p.u; features: { "tnum": 1 } }
        }
    }

    component Pildora: Rectangle {
        height: 66 * p.t; radius: height / 2; color: p.superficie
    }
    component Aparece: Item {
        id: ap
        property int orden: 0
        default property alias hijos: ap.data
        implicitWidth: childrenRect.width; implicitHeight: childrenRect.height
        opacity: p.activa ? 1 : 0
        visible: opacity > 0 || p.estado === "reposo"
        transform: Translate {
            y: p.activa || p.ahorro ? 0 : 46
            Behavior on y { SequentialAnimation { PauseAnimation { duration: p.activa ? ap.orden * 50 : 0 } NumberAnimation { duration: p.largo; easing.type: Easing.OutExpo } } }
        }
        Behavior on opacity { SequentialAnimation { PauseAnimation { duration: p.activa && !p.ahorro ? ap.orden * 50 : 0 } NumberAnimation { duration: p.ahorro ? 140 : 240; easing.type: Easing.OutCubic } } }
    }

    Pildora {
        anchors { left: columna.left; bottom: columna.bottom }
        width: invita.width + 44 * p.t
        opacity: p.estado === "reposo" && p.huella !== "" ? 1 : 0
        visible: opacity > 0
        Accessible.role: Accessible.AlertMessage
        Accessible.name: p.textoHuella
        Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Row {
            id: invita
            anchors.centerIn: parent
            spacing: 12 * p.t
            Text { anchors.verticalCenter: parent.verticalCenter; text: "fingerprint"; color: p.tonoHuella; font { family: "Atmosfera Iconos"; pixelSize: 30 * p.t } }
            Text { anchors.verticalCenter: parent.verticalCenter; text: p.textoHuella; color: p.huella === "mal" ? p.tonoHuella : "#f1e6ff"; font { family: "Rubik"; pixelSize: 19 * p.t; weight: Font.Medium } }
        }
    }

    Column {
        id: columna
        anchors { left: parent.left; leftMargin: 322 * p.u; bottom: parent.bottom; bottomMargin: 84 * p.u }
        spacing: 14 * p.t
        enabled: p.activa || p.estado === "reposo"

        Aparece {
            orden: 0
            Pildora {
                width: persona.width + 34 * p.t
                Row {
                    id: persona
                    x: 8 * p.t
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 14 * p.t
                    Rectangle {
                        width: 50 * p.t; height: width; radius: width / 2
                        color: p.acento
                        clip: false
                        Text {
                            anchors.centerIn: parent
                            visible: retrato.status !== Image.Ready
                            text: (p.usuario.replace(/[^0-9A-Za-z\u00C0-\u024F]/g, "").charAt(0) || "?").toUpperCase()
                            color: "#0d0d16"
                            font { family: "Rubik"; pixelSize: 25 * p.t; weight: Font.Medium }
                        }
                        Image {
                            id: retrato
                            anchors.fill: parent
                            visible: false
                            source: p.foto ? "file://" + p.foto : ""
                            sourceSize: Qt.size(128, 128)
                            fillMode: Image.PreserveAspectCrop
                        }
                        Rectangle { id: molde; anchors.fill: parent; radius: width / 2; visible: false; layer.enabled: true; layer.smooth: true }
                        MultiEffect {
                            anchors.fill: parent
                            visible: retrato.status === Image.Ready
                            source: retrato
                            maskEnabled: true
                            maskSource: molde
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1
                        }
                    }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: p.usuario; textFormat: Text.PlainText; color: "#f1e6ff"; font { family: "Rubik"; pixelSize: 24 * p.t; weight: Font.Medium } }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: p.huella !== "" && p.estado !== "verificando"
                        text: "fingerprint"
                        color: p.tonoHuella
                        font { family: "Atmosfera Iconos"; pixelSize: 26 * p.t }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: p.estado === "verificando" ? "Comprobando la contraseña…" : p.textoHuella ? p.textoHuella : p.bloqueo ? "Sesión bloqueada" : "Inicia sesión en Hyprland"
                        color: "#b8aecf"
                        font { family: "Rubik"; pixelSize: 17 * p.t }
                    }
                }
            }
        }
        Aparece {
            orden: 1
            Clave {
                id: clave
                width: 640 * p.t
                acento: p.acento; estado: p.estado; t: p.t
                onEnviar: p.envia()
                onEditado: { if (p.estado !== "verificando") { p.aviso = ""; limpia.stop(); if (p.estado === "reposo") p.abre(); else p.estado = "escribiendo" } }
                transform: Translate { id: sacude }
                SequentialAnimation {
                    running: p.estado === "error" && !p.ahorro
                    NumberAnimation { target: sacude; property: "x"; to: -14; duration: 63 }
                    NumberAnimation { target: sacude; property: "x"; to: 11; duration: 84 }
                    NumberAnimation { target: sacude; property: "x"; to: -7; duration: 84 }
                    NumberAnimation { target: sacude; property: "x"; to: 4; duration: 84 }
                    NumberAnimation { target: sacude; property: "x"; to: 0; duration: 105 }
                }
            }
            Pildora {
                id: globo
                readonly property bool mal: p.estado === "error"
                readonly property string mensaje: mal ? p.aviso + (p.mayus ? " · Bloq Mayús activado" : "")
                    : confirma.accion ? "Pulsa otra vez para " + confirma.accion
                    : p.mayus ? "Bloq Mayús activado" : ""
                property string ultimo: ""
                onMensajeChanged: if (mensaje) ultimo = mensaje
                Accessible.role: Accessible.AlertMessage
                Accessible.name: mensaje
                x: clave.width + 12 * p.t
                width: linea.width + 48 * p.t
                opacity: mensaje ? 1 : 0
                visible: opacity > 0
                transform: Translate { x: globo.mensaje || p.ahorro ? 0 : -24; Behavior on x { NumberAnimation { duration: 240; easing.type: Easing.OutExpo } } }
                Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                Row {
                    id: linea
                    anchors.centerIn: parent
                    spacing: 10 * p.t
                    readonly property color tono: globo.mal ? "#ff6b8b" : p.acento
                    Text { anchors.verticalCenter: parent.verticalCenter; text: globo.mal ? "error" : confirma.accion ? "power_settings_new" : "keyboard_capslock"; color: linea.tono; font { family: "Atmosfera Iconos"; pixelSize: 24 * p.t } }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: globo.ultimo; textFormat: Text.PlainText; color: linea.tono; font { family: "Rubik"; pixelSize: 18 * p.t; weight: Font.Medium } }
                }
            }
        }
        Aparece {
            orden: 2
            Row {
                spacing: 10 * p.t
                Pildora {
                    height: 54 * p.t
                    visible: p.distribucion !== "" || p.bateria >= 0
                    width: datos.width + 20 * p.t
                    Row {
                        id: datos
                        x: 10 * p.t
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6 * p.t
                        Boton {
                            visible: p.distribucion !== ""
                            acento: p.acento; t: p.t
                            icono: "keyboard"; iconoColor: p.acento
                            texto: p.distribucion; fuente: "JetBrainsMono Nerd Font"; letra: 18
                            Accessible.name: "Distribución del teclado: " + p.distribucion + ". Cambiar"
                            onPulsado: p.cambiarDistribucion()
                        }
                        Row {
                            visible: p.bateria >= 0
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 8 * p.t; rightPadding: 10 * p.t; leftPadding: 6 * p.t
                            Item {
                                width: 26 * p.t; height: 14 * p.t
                                anchors.verticalCenter: parent.verticalCenter
                                readonly property color tono: p.bateria <= 15 && !p.cargando ? "#ff6b8b" : p.acento
                                Rectangle { width: 23 * p.t; height: parent.height; radius: 4; color: "transparent"; border { width: 2; color: parent.tono } }
                                Rectangle { x: 4; y: 4; height: parent.height - 8; radius: 1; width: Math.max(2, (23 * p.t - 8) * p.bateria / 100); color: parent.tono }
                                Rectangle { x: 24 * p.t; width: 2.5 * p.t; height: 6 * p.t; radius: 1; anchors.verticalCenter: parent.verticalCenter; color: parent.tono }
                            }
                            Text { text: p.bateria + " %" + (p.cargando ? " +" : ""); color: "#f1e6ff"; font { family: "JetBrainsMono Nerd Font"; pixelSize: 18 * p.t; weight: Font.Medium } }
                        }
                    }
                }
                Pildora {
                    height: 54 * p.t
                    width: botones.width + 20 * p.t
                    Row {
                        id: botones
                        x: 10 * p.t
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2 * p.t
                        Repeater {
                            model: [
                                { id: "suspender", icono: "bedtime", texto: "Suspender" },
                                { id: "reiniciar", icono: "restart_alt", texto: "Reiniciar" },
                                { id: "apagar", icono: "power_settings_new", texto: "Apagar" }
                            ]
                            Boton {
                                required property var modelData
                                acento: p.acento; t: p.t
                                icono: modelData.icono
                                texto: confirma.accion === modelData.id ? "¿Seguro?" : modelData.texto
                                relleno: confirma.accion === modelData.id
                                onPulsado: {
                                    if (p.estado === "verificando") return
                                    if (confirma.accion === modelData.id) { confirma.accion = ""; confirma.stop(); p.energia(modelData.id) }
                                    else { confirma.accion = modelData.id; confirma.restart() }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    Timer { id: confirma; property string accion: ""; interval: 3500; onTriggered: accion = "" }
    FontLoader { source: Qt.resolvedUrl("../recursos/iconos.ttf") }
}
