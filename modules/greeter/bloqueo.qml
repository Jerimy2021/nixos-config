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

    WlSessionLock {
        id: candado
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
