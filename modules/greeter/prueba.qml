import QtQuick
import Quickshell
import "vista"

ShellRoot {
    id: raiz
    property int n: parseInt(Quickshell.env("ATMOSFERA_TURNO")) || 0
    onNChanged: fondos.elige(n)
    Component.onCompleted: fondos.elige(n)
    Fondos { id: fondos }
    Sistema { id: sistema }
    FloatingWindow {
        title: "Prueba de Atmósfera"
        implicitWidth: 1366; implicitHeight: 768
        color: "#0d0d16"
        Pantalla {
            id: pantalla
            anchors.fill: parent
            escena: fondos.escena; clima: fondos.turno.clima
            usuario: Quickshell.env("ATMOSFERA_NOMBRE") || Quickshell.env("USER") || "[Usuario]"
            foto: fondos.foto
            ahorro: sistema.ahorro; bateria: sistema.bateria; cargando: sistema.cargando
            mayus: sistema.mayus; distribucion: sistema.distribucion
            onActivaChanged: sistema.atento = activa
            onCambiarDistribucion: sistema.cambia()
            onEnergia: accion => console.log("Aquí se ejecutaría:", accion)
            onEnviada: texto => { espera.bien = texto !== "mal"; espera.restart() }
            onEntradaLista: otra.restart()
            Timer { id: espera; property bool bien; interval: 1200; onTriggered: bien ? pantalla.acepta() : pantalla.rechaza("") }
            Timer { id: otra; interval: 1200; onTriggered: { raiz.n++; pantalla.duerme() } }
        }
    }
}
