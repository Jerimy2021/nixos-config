import QtQuick
import Quickshell
import Quickshell.Io
import "ajustes.js" as Ajustes

Scope {
    id: f

    readonly property string memoria: Quickshell.env("ATMOSFERA_MEMORIA") || "/var/lib/atmosfera"
    readonly property string carpeta: memoria + "/fondos"
    readonly property string origen: imagen.text().trim()
    readonly property string foto: retrato.text().length > 0 ? carpeta + "/foto.jpg" : ""
    property var turno: ({ dato: Ajustes.respaldo[0], clima: "nieve", indice: 0 })
    readonly property var escena: Ajustes.escena(turno.dato, carpeta, Qt.resolvedUrl("recursos"))

    function lista() {
        return Ajustes.catalogo(catalogo.text());
    }

    function elige(n) {
        f.turno = Ajustes.turno(f.lista(), n);
    }

    function avanza() {
        var previo = parseInt(guardado.text());
        f.elige(isNaN(previo) ? 0 : previo + 1);
        guardado.setText(f.turno.indice + "\n");
        imagen.setText(f.turno.dato.origen + "\n");
    }

    function bloquea(veces) {
        f.turno = Ajustes.bloqueo(f.lista(), f.origen, veces);
    }

    FileView { id: catalogo; path: f.carpeta + "/catalogo.json"; blockLoading: true; printErrors: false }
    FileView { id: guardado; path: f.memoria + "/estado/turno"; blockLoading: true; printErrors: false }
    FileView { id: imagen; path: f.memoria + "/estado/imagen"; blockLoading: true; printErrors: false }
    FileView { id: retrato; path: f.carpeta + "/foto.lista"; blockLoading: true; printErrors: false }
}
