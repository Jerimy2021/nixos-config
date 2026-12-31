pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")

    property string query: ""
    property int selected: 0
    property var usage: ({})
    property var clips: []
    property var projects: []
    property var wallpapers: []
    property var shortcuts: []
    property var links: []
    property var emojis: []
    property string calcResult: ""
    property bool randomPending: false

    readonly property var commands: [
        { key: "wallpaper", icon: "\u{e1bc}", title: "Fondos", sub: "Cambia el fondo del workspace actual" },
        { key: "proyecto", icon: "\u{e2c8}", title: "Proyectos", sub: "Abre un proyecto reciente en Neovim" },
        { key: "clip", icon: "\u{e14f}", title: "Portapapeles", sub: "Historial de lo que copiaste" },
        { key: "ventanas", icon: "\u{e069}", title: "Ventanas", sub: "Salta a cualquier ventana abierta" },
        { key: "atajos", icon: "\u{e312}", title: "Atajos", sub: "Busca un atajo de teclado" },
        { key: "emoji", icon: "\u{e7f2}", title: "Emoji", sub: "Busca un emoji por su nombre" },
        { key: "enlaces", icon: "\u{e157}", title: "Enlaces", sub: "Tus enlaces rápidos" }
    ]

    readonly property var knownKeys: ({
        "foot": "SUPER + ENTER",
        "firefox": "SUPER + B",
        "nixfm": "SUPER + E"
    })

    readonly property var shortcutIcons: ({
        "Aplicaciones": "\u{e5c3}",
        "Ventanas": "\u{e069}",
        "Pestañas": "\u{e8d8}",
        "Workspaces": "\u{ea0f}",
        "Escritorio": "\u{e30c}",
        "Capturas": "\u{e412}",
        "Música": "\u{e405}"
    })

    readonly property var parsed: {
        var q = root.query;
        if (q.startsWith("=")) return { mode: "calc", arg: q.slice(1).trim() };
        if (!q.startsWith(">")) return { mode: "apps", arg: q.trim() };
        var body = q.slice(1);
        var space = body.indexOf(" ");
        var name = (space < 0 ? body : body.slice(0, space)).toLowerCase();
        if (root.commands.some(c => c.key === name)) return { mode: name, arg: body.slice(name.length).trim() };
        return { mode: "comandos", arg: name };
    }
    readonly property string mode: parsed.mode
    readonly property string arg: parsed.arg

    readonly property string sectionLabel: ({
        apps: "Aplicaciones",
        comandos: "Comandos",
        wallpaper: "Fondo del workspace " + Hypr.activeId,
        proyecto: "Proyectos recientes",
        clip: "Portapapeles",
        ventanas: "Ventanas abiertas",
        atajos: "Atajos de teclado",
        emoji: "Emojis",
        enlaces: "Enlaces rápidos",
        calc: "Calculadora"
    }[mode])

    readonly property string modeIcon: {
        var hit = root.commands.find(c => c.key === root.mode);
        if (hit) return hit.icon;
        if (root.mode === "calc") return "\u{ea5f}";
        if (root.mode === "comandos") return "\u{eb8e}";
        return "\u{e8b6}";
    }

    readonly property var results: {
        switch (root.mode) {
        case "apps": return root.appResults(root.arg);
        case "comandos": return root.commandResults(root.arg);
        case "wallpaper": return root.wallpapers.filter(w => root.matches(w.name, root.arg));
        case "proyecto": return root.projects.filter(p => root.matches(p.sub, root.arg)).slice(0, 60);
        case "clip": return root.clips.filter(c => root.matches(c.title, root.arg)).slice(0, 100);
        case "ventanas": return root.windowResults(root.arg);
        case "atajos": return root.shortcuts.filter(s => root.matches(s.title + " " + s.sub + " " + s.kbd, root.arg));
        case "emoji": return root.emojiResults(root.arg);
        case "enlaces": return root.links.filter(l => root.matches(l.title, root.arg));
        }
        return [];
    }

    readonly property color accent: {
        var item = root.mode === "wallpaper" ? root.results[root.selected] : null;
        var preview = item ? WallpaperPalette.colorFor(item.path) : undefined;
        return preview !== undefined ? preview : Theme.activeAccent;
    }

    onQueryChanged: root.selected = 0
    onModeChanged: root.load(root.mode)
    onArgChanged: if (root.mode === "calc") calcDelay.restart()

    function normalize(text) {
        return (text || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
    }

    function matches(text, arg) {
        var hay = root.normalize(text);
        return root.normalize(arg).split(/\s+/).every(word => hay.indexOf(word) !== -1);
    }

    function score(text, arg) {
        var hay = root.normalize(text);
        if (hay.length === 0) return 0;
        if (hay === arg) return 120;
        if (hay.startsWith(arg)) return 100;
        if (hay.indexOf(" " + arg) !== -1) return 80;
        if (hay.indexOf(arg) !== -1) return 60;
        var at = -1;
        for (var i = 0; i < arg.length; i++) {
            at = hay.indexOf(arg[i], at + 1);
            if (at === -1) return 0;
        }
        return 15;
    }

    function appResults(arg) {
        var needle = root.normalize(arg);
        var ranked = [];
        var entries = DesktopEntries.applications.values;
        for (var i = 0; i < entries.length; i++) {
            var app = entries[i];
            if (app.noDisplay) continue;
            var used = root.usage[app.id] || 0;
            var points = 1;
            if (needle.length > 0) {
                var extra = [app.genericName].concat(app.keywords || []).some(k => root.normalize(k).indexOf(needle) !== -1);
                points = Math.max(root.score(app.name, needle), extra ? 40 : 0);
                if (points === 0) continue;
            }
            ranked.push({ app: app, points: points + Math.min(used, 15), used: used });
        }
        ranked.sort((a, b) => b.points - a.points || b.used - a.used || a.app.name.localeCompare(b.app.name));
        var out = ranked.slice(0, 60).map(r => ({
            image: r.app.icon,
            icon: "\u{e5c3}",
            title: r.app.name,
            sub: r.app.genericName || r.app.comment || "",
            kbd: root.knownKeys[r.app.id] || "",
            run: () => root.launch(r.app)
        }));
        if (needle.length > 0) {
            out = out.concat(root.links.filter(l => root.matches(l.title, arg)));
        }
        return out;
    }

    function commandResults(arg) {
        return root.commands.filter(c => root.matches(c.key + " " + c.title, arg)).map(c => ({
            icon: c.icon,
            title: ">" + c.key,
            sub: c.sub,
            keepOpen: true,
            run: () => root.query = ">" + c.key + " "
        }));
    }

    function windowResults(arg) {
        return Hypr.clients.filter(c => c.mapped !== false && root.matches(c.title + " " + c.class, arg)).map(c => {
            var entry = DesktopEntries.heuristicLookup(c.class);
            return {
                image: entry ? entry.icon : "",
                icon: "\u{e069}",
                title: c.title || c.class,
                sub: c.class + " · workspace " + (c.workspace ? c.workspace.name : ""),
                run: () => Hypr.dispatch("hl.dsp.focus({ window = \"address:" + c.address + "\" })")
            };
        });
    }

    function emojiResults(arg) {
        var words = root.normalize(arg).split(/\s+/);
        var out = [];
        for (var i = 0; i < root.emojis.length && out.length < 264; i++) {
            var e = root.emojis[i];
            if (words.every(w => e.search.indexOf(w) !== -1)) out.push(e);
        }
        return out;
    }

    function launch(app) {
        var copy = Object.assign({}, root.usage);
        copy[app.id] = (copy[app.id] || 0) + 1;
        root.usage = copy;
        usageFile.setText(JSON.stringify(copy));
        if (app.runInTerminal) {
            Quickshell.execDetached({ command: ["foot", "-e"].concat(app.command), workingDirectory: app.workingDirectory || root.home });
        } else {
            app.execute();
        }
    }

    function load(mode) {
        if (mode === "clip") clipProc.running = true;
        else if (mode === "proyecto") projectProc.running = true;
        else if (mode === "ventanas") Hypr.refreshClients();
        else if (mode === "atajos") shortcutProc.running = true;
        else if (mode === "wallpaper") wallpaperProc.running = true;
    }

    function prefixFor(mode) {
        if (mode === "calc") return "=";
        return root.commands.some(c => c.key === mode) ? ">" + mode + " " : "";
    }

    function open(mode) {
        root.query = root.prefixFor(mode);
        root.selected = 0;
        root.load(root.mode);
    }

    function activate(index) {
        if (root.mode === "calc") {
            if (root.calcResult.length === 0) return;
            Quickshell.execDetached(["wl-copy", "--", root.calcResult]);
            UiState.closeAll();
            return;
        }
        var item = root.results[index];
        if (!item) return;
        if (!item.keepOpen) UiState.closeAll();
        if (item.run) item.run();
    }

    function move(step) {
        var last = root.results.length - 1;
        if (last >= 0) root.selected = Math.max(0, Math.min(last, root.selected + step));
    }

    function randomWallpaper() {
        root.randomPending = true;
        wallpaperProc.running = true;
    }

    function calcExpression(text) {
        var expr = text.replace(/(\d),(\d)/g, "$1.$2").replace(/%\s+de\s+/gi, "% * ").replace(/\s+a\s+/gi, " to ");
        return expr.startsWith("-") ? "0" + expr : expr;
    }

    Timer {
        id: calcDelay
        interval: 120
        onTriggered: {
            calcProc.running = false;
            if (root.arg.length === 0) {
                root.calcResult = "";
                return;
            }
            calcProc.command = ["qalc", "-t", root.calcExpression(root.arg)];
            calcProc.running = true;
        }
    }

    Process {
        id: calcProc
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.arg.length > 0) root.calcResult = text.trim().split("\n").pop().replace(/−/g, "-");
            }
        }
    }

    Process {
        id: clipProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.clips = text.split("\n").filter(line => line.indexOf("\t") !== -1).map(line => {
                    var at = line.indexOf("\t");
                    var id = line.slice(0, at);
                    var preview = line.slice(at + 1).trim();
                    var image = preview.match(/^\[\[ binary data (.+?) (\w+) (\d+x\d+) \]\]$/);
                    return {
                        icon: image ? "\u{e3f4}" : "\u{e873}",
                        title: image ? "Imagen " + image[3] : preview,
                        sub: image ? image[2].toUpperCase() + " · " + image[1] : "Texto",
                        run: () => Quickshell.execDetached(["bash", "-c", "printf '%s\\t' \"$1\" | cliphist decode | wl-copy", "launcher", id])
                    };
                });
            }
        }
    }

    Process {
        id: projectProc
        command: ["zoxide", "query", "-l"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.projects = text.split("\n").filter(path => path.length > 0 && path !== root.home).map(path => ({
                    icon: "\u{e2c8}",
                    title: path.slice(path.lastIndexOf("/") + 1) || path,
                    sub: path.startsWith(root.home) ? "~" + path.slice(root.home.length) : path,
                    mono: true,
                    run: () => Quickshell.execDetached(["foot", "-D", path, "-e", "nvim", "."])
                }));
            }
        }
    }

    Process {
        id: wallpaperProc
        command: ["bash", "-c", "find -L \"$HOME/Pictures/Wallpapers\" -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) | sort"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.wallpapers = text.split("\n").filter(path => path.length > 0).map(path => ({
                    path: path,
                    name: path.slice(path.lastIndexOf("/") + 1).replace(/\.[^.]+$/, ""),
                    keepOpen: true,
                    run: () => WorkspaceSync.setWallpaperForCurrent(path)
                }));
                if (!root.randomPending) return;
                root.randomPending = false;
                var others = root.wallpapers.filter(w => w.path !== WorkspaceSync.wallpaperFor(Hypr.activeId));
                if (others.length > 0) others[Math.floor(Math.random() * others.length)].run();
            }
        }
    }

    Process {
        id: shortcutProc
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                var seen = {};
                root.shortcuts = JSON.parse(text).filter(b => b.has_description && !seen[b.description] && (seen[b.description] = true)).map(b => b.description.split(" | ")).filter(p => p.length === 3).map(p => ({
                    icon: root.shortcutIcons[p[0]] || "\u{e312}",
                    title: p[2],
                    sub: p[0],
                    kbd: p[1]
                }));
            }
        }
    }

    FileView {
        path: root.home + "/.config/hypr/assets/quicklinks.txt"
        onLoaded: {
            root.links = text().split("\n").filter(line => line.indexOf("|") !== -1).map(line => {
                var at = line.indexOf("|");
                var command = line.slice(at + 1).trim();
                return {
                    icon: "\u{e157}",
                    title: line.slice(0, at).trim(),
                    sub: "Enlace rápido",
                    run: () => Quickshell.execDetached(["bash", "-c", command])
                };
            });
        }
    }

    FileView {
        path: root.home + "/.config/quickshell/config/emojis.json"
        onLoaded: {
            root.emojis = JSON.parse(text()).map(e => ({
                emoji: e[0],
                title: e[1],
                search: root.normalize(e[1] + " " + e[2]),
                run: () => Quickshell.execDetached(["bash", "-c", "sleep 0.3; wtype -- \"$1\" || wl-copy -- \"$1\"", "launcher", e[0]])
            }));
        }
    }

    FileView {
        id: usageFile
        path: Quickshell.statePath("launcher.json")
        printErrors: false
        onLoaded: {
            try {
                root.usage = JSON.parse(text());
            } catch (e) {
                root.usage = {};
            }
        }
    }
}
