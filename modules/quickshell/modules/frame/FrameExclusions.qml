import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

// Reserva real de espacio en Hyprland para el marco (Hito 006, Fase 3):
// 4 ventanas de layer-shell invisibles (1x1, sin pintar nada), una por
// lado, cada una anclada a UN SOLO borde con su propio exclusiveZone —
// evita la ambigüedad de anclar un PanelWindow a los 4 bordes a la vez
// con un único exclusiveZone (el protocolo wlr-layer-shell define
// exclusive_zone de forma clara solo cuando el ancla es un borde, o como
// mucho 3 con el `exclusiveZone` aplicado al borde "principal" — con los
// 4 anclados a la vez el resultado no está definido). Mismo patrón que
// `modules/drawers/Exclusions.qml` de caelestia-dots/shell (ver
// NIXOS_ARCHITECTURE_HITO_006.md §4/§13), reimplementado acá sin su
// `Caelestia.Config`.
//
// El ancho de la izquierda es el de la barra (bar.width, Fase 4) — las
// otras 3 reservan solo el grosor del marco (border.thickness). Separado
// del dibujo visual del marco (Frame.qml) a propósito: una ventana de
// layer-shell con `mask` implícitamente vacío (sin hijos que pinten nada)
// es 100% click-through, así no hace falta razonar sobre mouse/foco acá.
Variants {
    model: Quickshell.screens

    Item {
        id: root
        required property var modelData

        Exclusion {
            screen: root.modelData
            edge: "left"
            exclusiveZone: ShellConfig.barWidth
        }
        Exclusion {
            screen: root.modelData
            edge: "top"
            exclusiveZone: ShellConfig.borderThickness
        }
        Exclusion {
            screen: root.modelData
            edge: "right"
            exclusiveZone: ShellConfig.borderThickness
        }
        Exclusion {
            screen: root.modelData
            edge: "bottom"
            exclusiveZone: ShellConfig.borderThickness
        }

        component Exclusion: PanelWindow {
            // `screen` y `exclusiveZone` ya son propiedades nativas de
            // PanelWindow — no se redeclaran, solo se asignan en cada
            // instanciación de abajo.
            required property string edge

            anchors {
                left: edge === "left"
                top: edge === "top"
                right: edge === "right"
                bottom: edge === "bottom"
            }
            implicitWidth: 1
            implicitHeight: 1
            color: "transparent"
            // Capa por defecto (Top), igual que Frame.qml — ver ese
            // archivo para el hallazgo de por qué WlrLayer.Background
            // falló en vivo (el wallpaper de `awww` tapaba la capa).
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        }
    }
}
