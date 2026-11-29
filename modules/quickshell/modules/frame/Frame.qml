import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components

// Marco (Hito 006, Fase 3): una capa de fondo fullscreen por pantalla que
// rodea el escritorio con el color de superficie del sistema, dejando un
// hueco redondeado (radio ShellConfig.borderRounding) donde se tilean las
// ventanas reales — igual que docs/mockups/Barra03.dc.html.
//
// Técnica: en vez de "un rectángulo opaco con un agujero redondeado"
// (requeriría oddEven fill rule o una máscara), se compone el marco desde
// 4 franjas rectas que directamente NO pintan la zona del hueco (opaco
// solo en el borde) + 4 mosaicos ConcaveCorner en las esquinas del hueco,
// que son exactamente la misma pieza reusada de PR³04 / ConcaveCorner.qml
// pero leída al revés: acá el "agujero" de cada mosaico es lo que deja ver
// el wallpaper real (debajo, puesto por `awww`), y el resto del mosaico
// extiende el marco hasta justo donde empieza la curva. Ver
// NIXOS_ARCHITECTURE_HITO_006.md §13 para la derivación geométrica de las
// 4 posiciones/orientaciones.
//
// Capa Wayland: se probó primero WlrLayer.Background (razonando "debe
// quedar detrás de las ventanas") y falló en vivo — el wallpaper real de
// `awww` (también Background layer) quedó por ENCIMA del marco en el
// stacking de Hyprland entre dos clientes de la misma capa (orden no
// definido por el protocolo, confirmado con una captura real: el marco
// era completamente invisible, tapado por el wallpaper). Fix: capa por
// defecto (Top), igual que el resto de superficies de este shell
// (Bar/Dashboard/notificaciones, ninguna fija `WlrLayershell.layer`) — no
// hace falta estar "detrás" de las ventanas normales, alcanza con que las
// franjas del marco nunca se superpongan con el hueco donde Hyprland
// tilea (ver exclusiveZone en FrameExclusions.qml), así que Top layer
// (por encima del wallpaper, igual que todo lo demás) es correcto y más
// simple. Ver NIXOS_ARCHITECTURE_HITO_006.md §13 para el detalle completo
// del hallazgo.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }
        color: "transparent"
        exclusiveZone: 0 // la reserva real de espacio la hacen las FrameExclusion de abajo
        // Sin esto, Hyprland encoge esta ventana para "respetar" las
        // exclusiveZone de las FrameExclusion (y de la barra vieja/nueva)
        // — descubierto en vivo: el marco quedaba desplazado (48,48) y
        // angosto en vez de cubrir toda la pantalla. El marco es pura
        // decoración visual, nunca debe competir por espacio tileable.
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        readonly property int b: ShellConfig.borderThickness
        readonly property int barW: ShellConfig.barWidth
        readonly property int r: ShellConfig.borderRounding
        // Fix de feedback: el marco usaba Theme.tintSurface(surface, accent,
        // 0.6) — mismo truco que Bar.qml (Hito 004 §16.3) para que la
        // barra "siguiera" el acento. En el mockup (docs/mockups/
        // Barra03.dc.html) el marco es literalmente `t.bg`, un token de
        // fondo plano SIN mezclar el acento — el acento solo se usa en
        // elementos puntuales (ícono activo, pill de workspace, línea bajo
        // la pestaña), nunca en la superficie base. Confirmado en vivo que
        // el tono "verde oliva/café" reportado era justo ese tinte: el
        // acento derivado de matugen para el wallpaper actual es naranja
        // (#ff9070, ver ~/.cache/quickshell/active-accent.json), y mezclar
        // ese hue a muy baja luminosidad (la de Theme.surface, casi negra)
        // da un marrón oscuro, no verde — pero de cualquier forma no es lo
        // que pide el mockup. Theme.surface es flat.
        readonly property color frameColor: Theme.surface

        // --- Franjas rectas: cubren todo el marco EXCEPTO el hueco rectangular
        // (sin redondear todavía) delimitado por barW/b en cada lado. ---
        Rectangle {
            x: 0; y: 0
            width: win.width
            height: win.b
            color: win.frameColor
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }
        Rectangle {
            x: 0; y: win.height - win.b
            width: win.width
            height: win.b
            color: win.frameColor
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }
        Rectangle {
            x: 0; y: 0
            width: win.barW
            height: win.height
            color: win.frameColor
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }
        Rectangle {
            x: win.width - win.b; y: 0
            width: win.b
            height: win.height
            color: win.frameColor
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }

        // --- Las 4 esquinas del hueco, redondeadas (ver cabecera del
        // archivo para la derivación de posición/orientación de cada una). ---
        ConcaveCorner {
            x: win.barW; y: win.b
            size: win.r
            fillColor: win.frameColor
            corner: "br"
        }
        ConcaveCorner {
            x: win.width - win.b - win.r; y: win.b
            size: win.r
            fillColor: win.frameColor
            corner: "bl"
        }
        ConcaveCorner {
            x: win.barW; y: win.height - win.b - win.r
            size: win.r
            fillColor: win.frameColor
            corner: "tr"
        }
        ConcaveCorner {
            x: win.width - win.b - win.r; y: win.height - win.b - win.r
            size: win.r
            fillColor: win.frameColor
            corner: "tl"
        }
    }
}
