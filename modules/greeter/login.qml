import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Greetd
import "vista"

ShellRoot {
    id: raiz
    readonly property string usuario: Quickshell.env("ATMOSFERA_USUARIO") || ""
    readonly property string nombre: Quickshell.env("ATMOSFERA_NOMBRE") || usuario
    readonly property var sesion: JSON.parse(Quickshell.env("ATMOSFERA_SESION") || '["start-hyprland"]')
    property string clave: ""
    property bool lanzando: false
    signal aceptada()
    signal rechazada(string mensaje)

    settings.watchFiles: false

    Fondos { id: fondos }
    Component.onCompleted: fondos.avanza()

    Sistema { id: sistema }

    Connections {
        target: Greetd
        function onAuthMessage(mensaje, error, pide, eco) { if (pide) { Greetd.respond(raiz.clave); raiz.clave = "" } }
        function onAuthFailure(mensaje) { raiz.clave = ""; raiz.rechazada("Contraseña incorrecta") }
        function onError(mensaje) { raiz.clave = ""; raiz.rechazada("greetd: " + mensaje) }
        function onReadyToLaunch() { raiz.clave = ""; raiz.aceptada() }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: ventana
            required property var modelData
            readonly property bool principal: modelData === Quickshell.screens[0]
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "#0d0d16"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "atmosfera-login"
            WlrLayershell.keyboardFocus: principal ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Pantalla {
                id: pantalla
                anchors.fill: parent
                enabled: ventana.principal
                escena: fondos.escena
                clima: fondos.turno.clima
                usuario: raiz.nombre
                foto: fondos.foto
                ahorro: sistema.ahorro
                bateria: sistema.bateria
                cargando: sistema.cargando
                mayus: sistema.mayus
                distribucion: sistema.distribucion
                onActivaChanged: if (ventana.principal) sistema.atento = activa
                onCambiarDistribucion: sistema.cambia()
                onEnergia: accion => sistema.energia(accion)
                onEnviada: texto => {
                    if (!Greetd.available) { Qt.callLater(raiz.rechazada, "greetd no responde"); return }
                    raiz.clave = texto
                    Greetd.createSession(raiz.usuario)
                }
                onEntradaLista: if (ventana.principal && !raiz.lanzando) { raiz.lanzando = true; Greetd.launch(raiz.sesion, ["XDG_SESSION_TYPE=wayland", "XDG_CURRENT_DESKTOP=Hyprland", "XDG_SESSION_DESKTOP=hyprland"]) }
                Connections {
                    target: raiz
                    function onAceptada() { pantalla.acepta() }
                    function onRechazada(mensaje) { pantalla.rechaza(mensaje) }
                }
            }
        }
    }
}
