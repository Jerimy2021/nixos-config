import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import "ajustes.js" as Ajustes

Scope {
    id: s
    property bool atento: false
    property string distribucion: ""
    property bool mayus: false
    readonly property var pila: UPower.displayDevice
    readonly property bool hayPila: pila && pila.ready && pila.isLaptopBattery
    readonly property int bateria: hayPila ? Math.round(pila.percentage * 100) : -1
    readonly property bool cargando: hayPila && !UPower.onBattery
    readonly property string modo: Quickshell.env("ATMOSFERA_AHORRO") || "auto"
    readonly property bool ahorro: modo === "si" || (modo === "auto" && UPower.onBattery)

    function mira() { if (!teclado.running) teclado.running = true; if (!luz.running) luz.running = true }
    function cambia() {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"])
        luego.restart()
    }
    function energia(accion) {
        Quickshell.execDetached(["systemctl", { suspender: "suspend", reiniciar: "reboot", apagar: "poweroff" }[accion]])
    }
    onAtentoChanged: if (atento) mira()
    Component.onCompleted: mira()
    Timer { id: luego; interval: 120; onTriggered: s.mira() }
    Timer { interval: 700; repeat: true; running: s.atento; onTriggered: s.mira() }

    Process {
        id: teclado
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text)
                    const nombre = (d.keyboards.find(k => k.main) || d.keyboards[0] || {}).active_keymap
                    s.distribucion = Ajustes.corta(nombre)
                } catch (e) { s.distribucion = "" }
            }
        }
    }
    Process {
        id: luz
        command: ["sh", "-c", "cat /sys/class/leds/*::capslock/brightness 2>/dev/null | grep -q 1 && echo 1 || echo 0"]
        stdout: StdioCollector { onStreamFinished: s.mayus = text.trim() === "1" }
    }
}
