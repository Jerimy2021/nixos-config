pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Tokens + toggles del shell (Hito 006). Los valores de abajo son el
// fallback para desarrollo directo (`qs -p modules/quickshell`, que no pasa
// por home.nix) — en el sistema desplegado, home.nix genera
// config/shell-config.json (ver hosts/laptop/home.nix, derivación
// `quickshellModule`) a partir de un solo atributo Nix, para poder cambiar
// estos valores sin tocar QML. Mismo patrón de "archivo compartido, no IPC
// nuevo" que ya usan WorkspaceSync (active-accent.json) / WallpaperPalette
// (palette.json) — ver NIXOS_ARCHITECTURE_HITO_006.md §2.1.
//
// Estructura plana (no QtObject anidado por sección) a propósito: un
// singleton que recarga sus valores de forma asíncrona al cambiar el JSON
// en disco (FileView.watchChanges) necesita poder reasignar cada valor
// individualmente sin reconstruir sub-objetos — más simple de mantener
// reactivo que `border.thickness`/`bar.width` anidados.
Singleton {
    id: root

    readonly property string configPath: "/home/jerimy/.config/quickshell/config/shell-config.json"

    // --- Defaults (ver NIXOS_ARCHITECTURE_HITO_006.md §3 para el origen
    // de cada número — extraídos de docs/mockups/Barra03.dc.html) ---
    property int borderThickness: 10
    property int borderRounding: 25
    property int barWidth: 48
    property var barEntries: ["Logo", "Workspaces", "Clock", "Tray", "StatusIcons", "Power"]
    property int popoutRounding: 22
    property int moduleGap: 10
    property bool moduleActiveWindow: true
    property bool moduleTray: true
    property bool moduleCloud: true

    function applyFrom(json) {
        if (json.border) {
            if (json.border.thickness !== undefined) root.borderThickness = json.border.thickness;
            if (json.border.rounding !== undefined) root.borderRounding = json.border.rounding;
        }
        if (json.bar) {
            if (json.bar.width !== undefined) root.barWidth = json.bar.width;
            if (json.bar.entries !== undefined) root.barEntries = json.bar.entries;
        }
        if (json.popouts && json.popouts.rounding !== undefined) {
            root.popoutRounding = json.popouts.rounding;
        }
        if (json.moduleGap !== undefined) root.moduleGap = json.moduleGap;
        if (json.modules) {
            if (json.modules.activeWindow !== undefined) root.moduleActiveWindow = json.modules.activeWindow;
            if (json.modules.tray !== undefined) root.moduleTray = json.modules.tray;
            if (json.modules.cloud !== undefined) root.moduleCloud = json.modules.cloud;
        }
    }

    FileView {
        id: file
        path: root.configPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.applyFrom(JSON.parse(text()));
            } catch (e) {
                // JSON corrupto/incompleto — se queda con los defaults ya aplicados.
            }
        }
        // No existe todavía (ej. `qs -p modules/quickshell` en desarrollo
        // directo, sin pasar por home.nix) — se queda con los defaults de
        // arriba, sin tirar error.
        onLoadFailed: {}
    }
}
