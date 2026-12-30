pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Hito 004 / Item 2: al cambiar de workspace, dispara una transición de
// wallpaper (awww) y sincroniza el acento/glow de la barra. Se apoya en el
// evento nativo de Hyprland (Hypr.activeId, alimentado por hl.on/rawEvent),
// no en un mecanismo paralelo — ver directriz del brief de Hito 004.
Singleton {
    id: root

    readonly property var wallpapers: {
        try {
            return JSON.parse(catalog.text()).map(w => w.origen);
        } catch (e) {
            return [];
        }
    }

    onWallpapersChanged: {
        if (root.lastId === -1 || root.randomAssignments[root.lastId] || root.overrides[root.lastId]) return;
        root.lastId = -1;
        root.syncTo(Hypr.activeId);
    }

    FileView {
        id: catalog
        path: "/var/lib/atmosfera/fondos/catalogo.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        printErrors: false
    }

    FileView {
        id: loginWallpaper
        path: "/var/lib/atmosfera/estado/imagen"
        blockLoading: true
        printErrors: false
    }

    property int lastId: -1

    // Elecciones manuales desde el picker del dashboard (Hito 004 follow-up
    // 3): mapa workspace-id -> ruta, en memoria (se resetea con el proceso
    // qs, no se persiste a disco — no se pidió sobrevivir un restart). Sin
    // esto, un pick manual se vería un instante y luego "revertiría" al
    // ciclo fijo apenas se cambiara de workspace y se volviera.
    property var overrides: ({})

    // Hito 004 follow-up 15 (pedido explícito: "asignación aleatoria por
    // workspace en vez de un array fijo, sin pisar los picks manuales").
    // Antes wallpaperFor() sin override caía en un ciclo determinista
    // (wallpapers[(id-1) % n]) — ahora cae en un pick al azar, pero
    // CACHEADO acá la primera vez que se pide ese id, no re-tirado en cada
    // llamada (wallpaperFor() se llama en cada syncTo(), que a su vez
    // dispara en cada cambio de workspace — sin cachear, volver a un
    // workspace ya visitado mostraría una imagen DISTINTA cada vez, lo que
    // rompe la idea original de "cada workspace tiene una identidad visual
    // reconocible" que ya traía este archivo). overrides sigue
    // consultándose primero y nunca se toca acá — un pick manual sobrevive
    // aunque este workspace ya tuviera una asignación aleatoria.
    property var randomAssignments: ({})

    function wallpaperFor(id) {
        if (root.overrides[id]) return root.overrides[id];
        if (root.randomAssignments[id]) return root.randomAssignments[id];
        if (root.wallpapers.length === 0) return "";
        var first = Object.keys(root.randomAssignments).length === 0;
        var login = loginWallpaper.text().trim();
        var used = Object.values(root.randomAssignments).concat(Object.values(root.overrides));
        var unused = root.wallpapers.filter(w => used.indexOf(w) === -1);
        var free = unused.length > 0 ? unused : root.wallpapers;
        var pick = first && root.wallpapers.indexOf(login) !== -1 ? login : free[Math.floor(Math.random() * free.length)];
        var copy = Object.assign({}, root.randomAssignments);
        copy[id] = pick;
        root.randomAssignments = copy;
        return pick;
    }

    property var dots: null

    function originFor(id) {
        return root.dots ? root.dots.originOf(id) : "0.5,0.5";
    }

    function setWallpaperForCurrent(path) {
        var id = Hypr.activeId;
        var copy = Object.assign({}, root.overrides);
        copy[id] = path;
        root.overrides = copy;
        // syncTo() no hace nada si id === lastId (ya "sincronizado"); acá el
        // id no cambió pero SÍ cambió a qué wallpaper mapea, así que hay que
        // forzar que pase el guard.
        root.lastId = -1;
        root.syncTo(id);
    }

    // Acento matugen-derivado si ya está cacheado para este wallpaper
    // (WallpaperPalette.qml), si no el ciclo núcleo fijo — nunca bloquea el cambio
    // de workspace esperando a matugen.
    function applyAccent(id) {
        var derived = WallpaperPalette.colorFor(wallpaperFor(id));
        Theme.accentTarget = derived !== undefined ? derived : Theme.coreAccentFor(id);
    }

    // Hito 005 (ver NIXOS_FILEMANAGER_HITO05_PLAN.md §3.2): nixfm corre en
    // su PROPIO proceso QML, sin acceso a la memoria de este singleton —
    // no puede reproducir wallpaperFor()/randomAssignments/overrides (hay
    // aleatoriedad+estado en memoria acá que un proceso aparte no puede
    // recalcular). En vez de intentar duplicar esa lógica, se persiste acá
    // el resultado YA resuelto (Theme.activeAccent, después de vividize())
    // a un archivo chico — mismo patrón de "archivo compartido, no IPC
    // nuevo" que ya usa este proyecto (palette.json/WallpaperPalette.qml),
    // aplicado en el punto donde el valor ya está calculado en vez de
    // pedirle a cada proceso que lo recalcule por su cuenta.
    function colorToHex(c) {
        function h(v) { return Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16).padStart(2, '0'); }
        return "#" + h(c.r) + h(c.g) + h(c.b);
    }

    // Hito 005 follow-up 3 (ver docs/NIXOS_ARCHITECTURE_HITO_005.md §8):
    // active-accent.json ahora carga, además del acento suelto de siempre,
    // el set de roles cream/terracotta/gold que workspace-wallpaper cachea
    // por wallpaper en filemanager-palette.json (background/
    // alternateBackground/text/disabledText/activeBackground/activeText/
    // link — ver ese script para de dónde sale cada uno). Mergeado acá
    // (no en C++) para no duplicar lectura/parseo de JSON en dos lenguajes
    // — PaletteWatcher.cpp sigue leyendo un solo archivo, ahora con más
    // claves. Si el wallpaper todavía no tiene roles cacheados (primera
    // vez que se ve, matugen corriendo en background todavía) el merge
    // jq simplemente no aporta esas claves — PaletteWatcher.cpp tiene sus
    // propios defaults cream para ese caso, igual que ya hacía con accent.
    function writeActiveAccent() {
        var hex = root.colorToHex(Theme.accentTarget);
        var wallpaper = root.wallpaperFor(Hypr.activeId);
        var script =
            "mkdir -p \"$HOME/.cache/quickshell\"; " +
            "FMPAL=\"$HOME/.cache/quickshell/filemanager-palette.json\"; " +
            "OUT=\"$HOME/.cache/quickshell/active-accent.json\"; " +
            "WALLPAPER=\"$1\"; HEX=\"$2\"; " +
            "if [ -f \"$FMPAL\" ]; then " +
            "  jq -c --arg w \"$WALLPAPER\" --arg hex \"$HEX\" '(.[$w] // {}) + {hex: $hex}' \"$FMPAL\" > \"$OUT\" 2>/dev/null; " +
            "fi; " +
            "[ -s \"$OUT\" ] || printf '{\"hex\":\"%s\"}' \"$HEX\" > \"$OUT\"";
        accentProc.command = ["bash", "-c", script, "nixfm-accent", wallpaper, hex];
        accentProc.running = true;
    }

    Process {
        id: accentProc
    }

    function paintBorders() {
        var accent = root.colorToHex(Theme.accentTarget).slice(1);
        var light = root.colorToHex(Theme.mix(Theme.accentTarget, Qt.rgba(1, 1, 1, 1), 0.55)).slice(1);
        var border = "{ colors = { \"rgba(" + accent + "ff)\", \"rgba(" + light + "ff)\" }, angle = 45 }";
        var tab = "\"rgba(" + accent + "ff)\"";
        Quickshell.execDetached(["hyprctl", "eval",
            "hl.config({ general = { col = { active_border = " + border + " } }, " +
            "group = { col = { border_active = " + border + ", border_locked_active = " + border + " }, " +
            "groupbar = { col = { active = " + tab + ", locked_active = " + tab + " } } }, " +
            "decoration = { shadow = { color = \"rgba(" + accent + "66)\" } } })"]);
    }

    Connections {
        target: Hypr
        function onReloaded() { root.paintBorders(); }
    }

    Connections {
        target: Theme
        function onAccentTargetChanged() {
            root.writeActiveAccent();
            root.paintBorders();
        }
    }

    function syncTo(id) {
        root.applyAccent(id);
        if (id === lastId) return;
        lastId = id;
        proc.command = ["workspace-wallpaper", wallpaperFor(id), "grow", originFor(id)];
        proc.running = true;
    }

    Process {
        id: proc
    }

    Connections {
        target: Hypr
        function onActiveIdChanged() { root.syncTo(Hypr.activeId); }
    }

    // Si matugen termina en background *después* de que ya estemos parados
    // en ese workspace (primer visit), esto "sube de calidad" el acento del
    // hardcoded al derivado real sin que el usuario tenga que volver a
    // cambiar de workspace.
    Connections {
        target: WallpaperPalette
        function onCacheChanged() { root.applyAccent(Hypr.activeId); }
    }

    Component.onCompleted: {
        syncTo(Hypr.activeId);
        paintBorders();
    }
}
