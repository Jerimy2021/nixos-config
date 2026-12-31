import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import "vista"

ShellRoot {
    id: raiz
    readonly property string nombre: Quickshell.env("ATMOSFERA_NOMBRE") || Quickshell.env("USER") || ""
    property string clave: ""
    signal aceptada()
    signal rechazada(string mensaje)

    settings.watchFiles: false

    Fondos { id: fondos }
    FileView { id: cuenta; path: Quickshell.statePath("bloqueos"); blockLoading: true; printErrors: false }
    Component.onCompleted: {
        const veces = (parseInt(cuenta.text()) || 0) + 1
        fondos.bloquea(veces)
        cuenta.setText(veces + "\n")
        candado.locked = true
    }

    Sistema { id: sistema }

    PamContext {
        id: pam
        config: Quickshell.env("ATMOSFERA_PAM") || "login"
        onPamMessage: if (responseRequired) { respond(raiz.clave); raiz.clave = "" }
        onCompleted: r => {
            raiz.clave = ""
            if (r === PamResult.Success) raiz.aceptada()
            else raiz.rechazada(r === PamResult.MaxTries ? "Demasiados intentos" : r === PamResult.Error ? "Error de PAM" : "Contraseña incorrecta")
        }
    }

    PamContext {
        id: dedo
        property bool lista: false
        property bool oida: false
        property int fallos: 0
        property int averias: 0
        property real inicio: 0
        readonly property bool agotada: fallos >= 5
        readonly property string estado: agotada ? "agotada" : aviso.running ? "mal" : lista ? "lista" : ""

        function escucha() {
            if (!config || active || agotada || !candado.locked) return
            reintento.stop()
            oida = false
            inicio = Date.now()
            start()
        }
        function espera(ms) { reintento.interval = ms; reintento.restart() }
        function renueva() { abort(); averias = 0; espera(1500) }

        config: Quickshell.env("ATMOSFERA_HUELLA") || ""
        onPamMessage: if (!messageIsError) { oida = true; lista = true }
        onCompleted: r => {
            if (r === PamResult.Success) { pam.abort(); raiz.clave = ""; raiz.aceptada(); return }
            const vencida = oida && r === PamResult.Error && Date.now() - inicio > 9000
            const ajena = oida && r !== PamResult.Error
            if (ajena) { fallos++; aviso.restart() }
            averias = ajena || vencida ? 0 : averias + 1
            lista = averias === 0
            espera(averias > 0 ? Math.min(60000, 1000 * Math.pow(2, averias)) : 300)
        }
    }
    Timer { id: reintento; onTriggered: dedo.escucha() }
    Timer {
        property real antes: Date.now()
        interval: 2000
        running: candado.locked
        repeat: true
        onTriggered: {
            const ahora = Date.now()
            if (ahora - antes > 6000) dedo.renueva()
            antes = ahora
        }
    }
    Timer { id: aviso; interval: 2200 }

    WlSessionLock {
        id: candado
        onLockedChanged: dedo.escucha()
        WlSessionLockSurface {
            id: superficie
            color: "#0d0d16"
            Pantalla {
                id: pantalla
                anchors.fill: parent
                bloqueo: true
                escena: fondos.escena
                clima: fondos.turno.clima
                usuario: raiz.nombre
                foto: fondos.foto
                ahorro: sistema.ahorro
                bateria: sistema.bateria
                cargando: sistema.cargando
                mayus: sistema.mayus
                distribucion: sistema.distribucion
                huella: dedo.estado
                onDespierta: dedo.escucha()
                onActivaChanged: sistema.atento = activa
                onCambiarDistribucion: sistema.cambia()
                onEnergia: accion => sistema.energia(accion)
                onEnviada: texto => { raiz.clave = texto; if (!pam.active && !pam.start()) Qt.callLater(raiz.rechazada, "No se pudo iniciar PAM") }
                onEntradaLista: { candado.locked = false; Qt.quit() }
                Connections {
                    target: raiz
                    function onAceptada() { pantalla.acepta() }
                    function onRechazada(mensaje) { pantalla.rechaza(mensaje) }
                }
            }
        }
    }
}
