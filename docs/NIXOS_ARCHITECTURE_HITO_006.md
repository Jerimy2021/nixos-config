# NixOS + Hyprland — Mapa de Arquitectura del Sistema
## Jerimy's Laptop | Hito 006 — Shell estilo caelestia (marco + barra lateral + popouts + Cloud)

**Fecha del checkpoint:** 2026-11-29 (actualizado el mismo día tras la revisión de Jerimy — ver §8, ya resuelto)
**Estado:** **Checkpoint aprobado, arrancando por el spike de la Fase 0.5 (esquinas cóncavas).** Las 6 preguntas abiertas de la primera versión de este documento ya tienen respuesta (§8) — ningún otro punto del plan original cambió. Rama: `hito-06-shell-frame`. Sin commits de implementación "real" todavía — el spike (§8.6/Fase 0.5) es deliberadamente standalone, fuera de `modules/quickshell/`, y no se integra al árbol hasta que Jerimy lo apruebe viéndolo en su pantalla.
**Precede a:** `NIXOS_ARCHITECTURE_HITO_004.md` (QuickShell: bar horizontal arriba, dashboard, notificaciones, menú de energía — con 11 addendums de pulido) y `NIXOS_ARCHITECTURE_HITO_005.md` (file manager `nixfm`, no tocado por este hito). `NIXOS_SHELL_VIDEO_ANALYSIS.md` documenta la primera ronda de investigación contra `caelestia-dots/shell`; este hito hace una segunda ronda, más profunda, sobre partes del mismo repo que esa primera ronda no cubrió (`modules/drawers/`, `modules/bar/` completo).
**Uso:** Adjuntar junto a Hito 004 (toda la base de `Theme.qml`, `Hypr.qml`, `UiState.qml`, `WorkspaceSync.qml`, patrones de animación) al empezar cualquier fase de implementación de este hito.

---

## 0. Resumen ejecutivo

Jerimy pidió un rediseño de layout: pasar de una barra horizontal arriba (Hito 004) a un **marco** que rodea toda la pantalla + una **barra lateral izquierda** de 48px + **popouts que nacen del marco** (no ventanas flotantes sueltas) + una **pestaña central de ventana activa** + una **esquina Cloud** (GCP/AWS) arriba a la derecha. El diseño visual ya está aprobado como HTML de alta fidelidad (`docs/mockups/Barra03.dc.html`), que se usó como fuente de verdad para extraer tokens exactos (§4).

**Explícitamente NO se toca en este hito:** matugen, `WorkspaceSync.qml` (wallpaper+acento por workspace), el manejo de pantallas/HDMI (`Hdmi.qml`/`HdmiMenu.qml`), la lógica de `Hypr.qml`, el pipeline de wallpaper (`awww`+`workspace-wallpaper`). Estos siguen funcionando exactamente igual — el acento activo (`Theme.activeAccent`) sigue siendo la fuente de verdad de color para el nuevo marco/barra/popouts.

**Lo que sí cambia de raíz:** la estructura visual completa de `modules/quickshell/modules/bar/` (de horizontal-arriba a vertical-izquierda, de "Capsule genérica reusada" a "entries por archivo"), la relación entre barra y popouts (de "PanelWindow top-right independiente" a "popout que nace del borde derecho de la barra, con esquina cóncava hacia el marco"), y la aparición de dos conceptos nuevos sin precedente en el repo: el marco (`frame`) como capa de fondo fullscreen con exclusión real de espacio para Hyprland, y la esquina Cloud (GCP/AWS) con polling de `gcloud`/`aws`.

**Segunda ronda de investigación sobre `caelestia-dots/shell` (clonado read-only en `/tmp/caelestia`, GPLv3, no instalado):** la primera ronda (Hito 004 / `NIXOS_SHELL_VIDEO_ANALYSIS.md`) ya cubrió `modules/bar/components/`, `modules/dashboard/`, `modules/notifications/`, `modules/session/`. Esta ronda leyó específicamente `modules/drawers/` (el mecanismo de marco+exclusión+máscara de click-through) y `modules/bar/popouts/` (que no existían como carpeta separada la vez anterior — el repo de referencia evolucionó). Hallazgo más importante, que cambia la estrategia de implementación de las esquinas cóncavas: **ver §6**.

---

## 1. Qué se mantiene intacto (no forma parte del alcance de este hito)

| Pieza | Archivo(s) | Por qué no se toca |
|---|---|---|
| Wallpaper + acento por workspace | `services/WorkspaceSync.qml` | Pedido explícito de Jerimy: "se quedan tal cual". El nuevo marco/barra consumen `Theme.activeAccent` exactamente como ya lo hace `Bar.qml` hoy (`Theme.tintSurface`). |
| Paleta matugen-derivada | `services/WallpaperPalette.qml`, `scripts.nix` (`workspace-wallpaper`) | Mismo motivo — pipeline ya probado en vivo en 2 acentos distintos (Hito 004 §16.3). |
| Pantallas / HDMI | `services/Hdmi.qml`, `modules/hdmi/HdmiMenu.qml`, `modules/bar/SystemCapsules.qml` (cápsula HDMI condicional) | Pedido explícito. La cápsula HDMI se **reubica** (vive ahora en el entry de Status del sidebar) pero su lógica de detección/popout no cambia — ver §9.2 para la duda abierta sobre su estilo. |
| `services/Hypr.qml`, `services/Network.qml`, `services/BluetoothStatus.qml`, `services/Battery.qml`, `services/Volume.qml`, `services/NotifServer.qml` | — | Son las fuentes de datos que los nuevos popouts (Red/Bluetooth/Batería/Media) van a reutilizar tal cual, según el brief. |
| `modules/filemanager/` (nixfm), Hito 005 completo | — | Subsistema no relacionado; solo comparte `active-accent.json` como integración de color, que no cambia. |

---

## 2. Arquitectura nueva — adaptadores intercambiables

```
modules/quickshell/
  config/ShellConfig.qml        # NUEVO — singleton: tokens + toggles + orden de entries
  modules/frame/                 # NUEVO — marco fullscreen + exclusiones + máscara click-through
  modules/bar/
    Bar.qml                      # REESCRITO — ahora solo recorre ShellConfig.bar.entries
    entries/                     # NUEVO — Logo, Workspaces, Clock, Tray, StatusIcons, Power
    popouts/                     # NUEVO — Network, Bluetooth, Battery, Discord, GoogleChat, Media
  modules/topTabs/                # NUEVO — ActiveWindowTab (centro) + CloudCorner (esquina)
  services/
    cloud/                       # NUEVO — CloudGcp.qml, CloudAws.qml, misma interfaz
    (Theme.qml, Hypr.qml, Network.qml, BluetoothStatus.qml, Battery.qml, Volume.qml,
     NotifServer.qml, WorkspaceSync.qml, WallpaperPalette.qml, Hdmi.qml — sin tocar)
```

**Lo que se retira por completo** (verificado por grep de referencias antes de borrar, mismo criterio que la deprecación de ML4W en Hito 003): `modules/bar/Workspaces.qml` (horizontal) y `modules/bar/SystemCapsules.qml`/`AppLaunchers.qml` en su forma actual de "Row de Capsule genérica" — su lógica (qué ícono, qué acento, qué proceso dispara) se **migra**, no se borra, a los `entries/` nuevos. `modules/bar/Capsule.qml` probablemente sigue existiendo como base interna reusada por varios `entries/`, pero deja de ser el patrón público de la barra (hoy `Bar.qml` instancia `Capsule` directo; el nuevo `Bar.qml` solo conoce `ShellConfig.bar.entries` y un `Loader` por entry).

**`PowerMenu.qml`, `NotificationCenter.qml`/`NotificationPopups.qml`, `WallpaperPickerPopup.qml`, `NetworkMenu.qml`, `HdmiMenu.qml`, `Dashboard.qml`:** no mencionados en el brief. Ver §9.1-§9.3 — son las piezas con destino ambiguo que necesitan tu confirmación antes de tocarlas.

### 2.1 `ShellConfig.qml` — contrato propuesto

```qml
pragma Singleton
Singleton {
    readonly property QtObject border: QtObject {
        readonly property int thickness: 10
        readonly property int rounding: 25
    }
    readonly property QtObject bar: QtObject {
        readonly property int width: 48
        // orden de entries — cada string resuelve a modules/bar/entries/<Nombre>.qml
        readonly property var entries: ["Logo", "Workspaces", "Clock", "Tray", "StatusIcons", "Power"]
    }
    readonly property QtObject popouts: QtObject {
        readonly property int rounding: 22
    }
    readonly property int moduleGap: 10
    readonly property QtObject modules: QtObject {
        property bool activeWindow: true
        property bool tray: true
        property bool cloud: true
    }
}
```

Generado desde `home.nix` vía `xdg.configFile` con un JSON (pedido explícito del brief, "ideal: que se generen desde opciones de Nix"). Propuesta concreta: un archivo `modules/quickshell/config/shell-config.json` generado por Nix (`builtins.toJSON` sobre un atributo de `home.nix`), enlazado vía `xdg.configFile."quickshell/config/shell-config.json".text = builtins.toJSON { ... }`, y `ShellConfig.qml` lo lee con `FileView`/`Qt.labs.settings` igual que `WallpaperPalette.qml` ya lee JSON cacheado hoy. Evita hardcodear los toggles en QML y cumple "cambiarlos sin tocar QML" sin inventar un mecanismo de config nuevo (reusa el patrón de archivo compartido que el repo ya usa en 3 lugares: `active-accent.json`, `filemanager-palette.json`, `quicklinks.txt`).

### 2.2 Interfaz común de los adaptadores Cloud

```qml
// contrato que CloudGcp.qml y CloudAws.qml implementan igual
property string status      // "active" | "expired" | "unknown"
property string account
property var profiles        // lista de nombres
property string current      // perfil/config activo
property int minutesLeft
function activate(name)
function openTerminal()
function renew()
```

`CloudGcp.qml`: `gcloud config configurations list --format=json` (lista+activo), `gcloud config configurations activate <name>` (`activate`), `gcloud auth print-access-token` cada 5 min vía `Timer`+`Process` (si falla → `expired`). `openTerminal()` lanza `foot` con `CLOUDSDK_ACTIVE_CONFIG_NAME` exportado.
`CloudAws.qml`: perfiles parseados de `~/.aws/config` (leer con `FileView`, un `Process` de `cat`+regex en JS, o `aws configure list-profiles` — a decidir en Fase 8, probablemente más simple parsear el `.ini` a mano que invocar la CLI dos veces), estado vía `aws sts get-caller-identity --profile X` cada 5 min. `renew()` lanza `foot -e aws sso login --use-device-code --profile X`. `openTerminal()` lanza `foot` con `AWS_PROFILE` exportado.

Ambos quedan listados en `CloudCorner.qml` como un `Repeater`/dos bloques explícitos (mismo criterio que `SystemCapsules.qml` hoy: "bloques explícitos, no Repeater sobre un modelo" cuando son solo 2-4 ítems con lógica distinta cada uno — ver Hito 004 §20.1).

---

## 3. Especificación visual — tokens extraídos de `docs/mockups/Barra03.dc.html`

El mockup es HTML/CSS con variables nombradas (`{{...}}`) — estos son los valores reales que ya trae por default, confirmados leyendo el script del propio mockup (`renderVals()`), no estimados:

| Token | Valor | Variable del mockup |
|---|---|---|
| Marco (thickness) | **10px** | `B` (`thickness`, editable 0-24) |
| Redondeo del wallpaper | **25px** | `R` (`rounding`, editable 0-40) |
| Ancho de la barra | **48px** | `W` (`barWidth`, editable 40-64) |
| Radio de popouts/pestañas (esquina cóncava) | `min(R, 22)` = **22px** con R=25 | `PR` |
| Gap entre módulos de la barra | 10px (`gap: 10px` entre pills) | — |
| Transición de color de tema (acento, superficies) | 500ms ease | `.tc` |
| Transición general (hover, popout open/close) | **420ms**, `cubic-bezier(.38,1.21,.22,1)` ≈ `Easing.OutBack` con overshoot leve | `.tr` |
| Crossfade de wallpaper | **650ms** ease | `.fade` |
| Fuente UI | Rubik 400/500 | `font-family: 'Rubik'` |
| Fuente monoespaciada (reloj, IDs) | JetBrains Mono 500 | ya instalada (`nerd-fonts.jetbrains-mono`) — confirmar si alcanza o si hace falta el paquete no-Nerd `JetBrains Mono` puro para que `font-family: "JetBrains Mono"` resuelva igual (Nerd Font patcheada normalmente conserva el nombre de familia original, pero hay que confirmarlo en vivo) |
| Fuente de íconos | Material Symbols Rounded (`opsz,wght,FILL,GRAD@24,400,0..1,0`) | `pkgs.material-symbols` (confirmado disponible en nixpkgs, `nix search`) |

### 3.1 Estructura del marco (coordenadas exactas del mockup)

- `nav` (la barra): `left:0; top:0; bottom:0; width:W` — **el ancho de la barra ocupa todo el margen izquierdo**, no hay un `B` adicional a la izquierda. El color de fondo de la barra es el mismo que el marco (`t.bg`), así que visualmente la barra *es* el lado izquierdo del marco, engrosado.
- Área de wallpaper: `left:W; top:B; right:B; bottom:B; border-radius:R`. Es decir, el marco mide `B=10px` en top/right/bottom, pero `W=48px` a la izquierda (la barra).
- **Implicación para Hyprland (gaps/exclusiveZone):** el `PanelWindow` de la barra reserva `exclusiveZone: W` (48) a la izquierda. Los otros tres lados necesitan un gap de `B` (10) para que las ventanas tileadas respeten el marco — Hyprland soporta `gaps_out` asimétrico por lado en versiones recientes (sintaxis string `"top,right,bottom,left"` en `hl.config({general={gaps_out = "10,10,10,58"}})`, a **verificar en vivo en Fase 3**, no asumida). El `58` del lado izquierdo en ese ejemplo asume que gaps_out se mide desde el borde de pantalla sin restar ya el exclusiveZone de la barra — hay que confirmar si Hyprland suma ambos o si hay doble-conteo, mismo tipo de gotcha ya documentado en Hito 004 §18.2 para `margins.top` de popouts (ahí "el margin se suma ENCIMA de la exclusiveZone, no se mide desde cero" — probablemente aplique análogamente acá, a confirmar).

### 3.2 Pestaña de ventana activa (centro, arriba)

Ancla centrada horizontalmente **en el centro del área de wallpaper**, no de toda la pantalla (`tabX = W + (1366 - W - B) / 2` en el mockup) — nace del borde superior del marco, con dos esquinas cóncavas (ver §6) donde se une al marco. Contenido: ícono Material Symbol + nombre de la `class` de Hyprland (ej. `foot`, `nvim`, `Firefox`) — **sin título de ventana, sin ruta**. Si no hay ventana enfocada (o es el escritorio): `Escritorio`. Fuente de datos: ya existe `Hypr.qml` (`hyprctl clients -j`) pero expone `clients`/`clientsByWorkspace`, no "ventana enfocada actual" — hace falta agregar algo como `Hypr.activeClient` (derivar de `Hyprland.activeToplevel` si `Quickshell.Hyprland` lo expone con `.lastIpcObject.class`, o seguir el patrón ya usado: pedir `hyprctl activewindow -j` por `Process` en un evento `activewindow`/`focusedmon`).

### 3.3 Esquina Cloud (arriba derecha)

Misma altura que la pestaña de ventana activa (`tabH = B + 30`), ancla top-right, esquina cóncava hacia la izquierda (donde se une al resto del marco) y hacia abajo (donde se une al borde derecho). Colapsada: ícono `cloud` + dos chips (`GCP`/`AWS`) con punto de estado. Al click: panel que baja (`translateY` animado) desde la misma esquina, ancho 400px, con una tarjeta por proveedor (cuenta/proyecto activo, píldora de estado, selector de perfil desplegable, botón Renovar condicional, botón Terminal).

### 3.4 Barra lateral — de arriba a abajo (coordenadas/contenido exactos del mockup)

1. Logo `ac_unit` (copo de nieve), color acento, arriba del todo.
2. Píldora vertical de workspaces: ancho 28px, cada punto 8px de ancho / activo se alarga a 26px (alto fijo, a diferencia de la barra horizontal actual donde la dimensión animada era `width` — acá es análogo pero en la lectura vertical del pill sigue siendo el eje largo del punto, no literalmente "height" en el layout CSS porque los puntos ya son horizontales dentro de una columna... **ojo**: en el mockup cada `button` de workspace mide `width:8px; height:{{w.h}}px` — es decir, el punto sigue siendo angosto (8px) y el que crece es el **alto** (8→26px) dentro de la columna vertical. Esto es lo opuesto a `Workspaces.qml` actual (ancho crece en una fila horizontal) — hay que invertir el eje animado, no solo rotar el layout.
3. Reloj centrado en el espacio flexible restante (`flex:1`): `HH` sobre `MM` en JetBrains Mono 15px, línea de acento de 14×2px, día abreviado + número debajo (11px, color secundario). **Sin interacción de click/hover mencionada explícitamente en el mockup** — a diferencia de la barra horizontal actual donde el reloj abre el Dashboard. Ver §9.1.
4. Tray (píldora, ancho 32px): Discord (ícono `forum`, badge de punto rojo fijo — en el mockup el punto es siempre visible, no condicional a "hay menciones", a confirmar si es intencional o simplificación del mockup), Google Chat (ícono `chat`, badge del mismo color que el ícono), Spotify (ícono `graphic_eq`/`music_note` según está reproduciendo). Clic izquierdo abre popout individual; clic derecho → menú nativo del tray (`StatusNotifierItem`, fuera del alcance de QML puro — requiere `Quickshell.Services.SystemTray` o equivalente, a confirmar disponibilidad en Fase 7).
5. Estado (píldora, ancho 32px): Red (`wifi`), Bluetooth (`bluetooth`), Batería (`battery_full` rotado 90°). Mismo patrón de click-abre-popout que ya existe hoy (`NetworkMenu`/toggle bluetooth/no hay popout de batería hoy — es nuevo).
6. Power al final, fuera de cualquier píldora, ícono `power_settings_new` en rojo. El mockup no muestra ningún popout/confirmación para este botón (es un botón suelto, sin estado `active`) — contrasta con el `PowerMenu.qml` actual (panel con 5 acciones + hold-to-confirm). Ver §9.3.

### 3.5 Popouts (nacen del borde derecho de la barra)

Todos anclan `left: W` (justo al borde derecho de la barra, no de la pantalla) con un `bottom` distinto cada uno (alineado a la altura de su ícono en la píldora correspondiente) y una esquina cóncava arriba-izquierda y abajo-izquierda (donde se sueldan a la barra). Radio de las esquinas normales: mismo `PR` que la pestaña activa y el cloud corner. Contenido ya detallado en el prompt original — confirmado 1:1 contra el mockup real (Discord con 2 filas de conversación + mic/deaf/abrir; Música con carátula+progreso+transporte con botón play que cambia de pastilla a círculo al pausar — `playRadius: s.playing ? 16 : 24`, dato exacto del mockup; Red con toggle+lista+ajustes; Bluetooth con toggle+dispositivos+buscar; Batería con porcentaje+barra+3 perfiles; Google Chat con lista de conversaciones → thread con mensajes burbuja + input de respuesta).

### 3.6 Colores del tray (confirmados exactos del mockup, 5 temas de ejemplo)

El mockup trae 5 presets de tema (3 oscuros con distinto acento núcleo + 1 "papel" claro), todos comparten la tabla de colores por marca que ya estaba en el prompt original — confirmado que coincide carácter por carácter con lo que trae el script del mockup (`themes[]` en `renderVals()`). Sin sorpresas acá, los valores de la tabla del prompt son correctos.

---

## 4. Hallazgo clave de investigación — esquinas cóncavas (§6 del prompt original)

Se clonó `caelestia-dots/shell` read-only en `/tmp/caelestia` (GPLv3, no instalado) y se leyó específicamente `modules/drawers/` (no cubierto por la investigación de Hito 004, que se centró en bar/dashboard/notifications/session) y `modules/bar/popouts/` (carpeta que no existía como tal en la versión del repo consultada en Hito 004 — el proyecto de referencia evolucionó entre sesiones).

**Hallazgo con impacto directo en la viabilidad de "popouts que nacen del marco con esquina cóncava":**

1. `modules/drawers/Exclusions.qml`: el marco/exclusión en el proyecto real **no dibuja ningún borde visual** — son 4 `StyledWindow` de layer-shell (uno por lado) con `exclusiveZone: Config.border.thickness` y `mask: Region {}` (máscara vacía → la ventana reserva espacio en Hyprland pero es 100% click-through e invisible). El color/redondeo del "marco" que se ve en los videos/mockups de Caelestia es en realidad el fondo (`Background.qml`) + el hueco donde se recorta el wallpaper con `radius`, no una superficie de marco separada. **Esto confirma el enfoque que ya proponíamos**: el marco es el `color` de fondo detrás de todo, y el wallpaper es un rectángulo redondeado encima — no hace falta un componente "Frame" que dibuje bordes, solo que el fondo general sea del color del marco y el wallpaper-rect tenga el inset correcto (esto SÍ es nuevo respecto a hoy, porque hoy no hay ningún "fondo detrás del wallpaper" — el wallpaper real lo pone `awww` a nivel de compositor, fuera de QuickShell).
2. `modules/drawers/Regions.qml`: la máscara de click-through de los paneles flotantes (dashboard, sidebar, osd, etc.) se calcula con `Region`+`Intersection.Subtract/Xor` — álgebra de regiones rectangulares, **nada cóncavo acá tampoco**. Las "esquinas cóncavas que se sueldan al marco" que se ven en los mockups de este proyecto de referencia **no son una máscara de click-through** — son una decoración visual del propio panel.
3. **La pieza que sí dibuja esquinas cóncavas/invertidas de verdad** es `plugin/src/Caelestia/Blobs/` (`BlobInvertedRect`, `BlobGroup`, `BlobMaterial`) — **es un material de scene graph en C++ con shader propio**, no QML/JS puro. Es decir: el efecto visual exacto que pide el mockup de Jerimy (esquina que parece "mordida" por un círculo, soldando el popout al marco) en el proyecto de referencia real **requiere su plugin nativo compilado**, el mismo que todas las rondas anteriores de este repo decidieron explícitamente no adoptar (Hito 004 §16.1/§16.6, "ningún componente de esta ronda requiere empaquetar el plugin nativo como derivación Nix").

**Decisión propuesta (a confirmar con Jerimy, ver §9.4):** no portar `BlobInvertedRect` ni escribir un plugin C++ nuevo. Alternativa sin dependencias nativas: dibujar cada esquina cóncava como un componente `ConcaveCorner.qml` usando `QtQuick.Shapes` (`Shape`+`ShapePath` con `PathArc`+`PathLine` definiendo el contorno exacto del parche — un cuadrado de `PR×PR` del color del marco, con una esquina cóncava real trazada como vector, no como máscara de gradiente tipo CSS). Esto es 100% QML/JS estándar (`QtQuick.Shapes` ya está en uso en el repo para el arco de `PowerMenu.qml` y `CircularGauge.qml`), sin shader custom ni plugin nativo. **Riesgo real:** nunca se ha probado una curva cóncava (no solo un arco convexo de progreso) con `Shape` en este repo — se recomienda un spike aislado de 1 esquina antes de construir las ~10 superficies que la necesitan (pestaña activa ×2 esquinas, cloud corner ×2, cada popout ×2) para confirmar que el render se ve limpio (anti-aliasing, sin artefactos en los extremos del arco) antes de comprometerse al patrón en todo el shell.

**Técnica CSS del mockup original (`radial-gradient(circle at X Y, transparent {{PR}}px, {{t.bg}} {{PRb}}px)`)** — funciona en CSS porque el navegador compone el gradiente sobre lo que sea que esté detrás. En QtQuick, un `RadialGradient` (de `Qt5Compat.GraphicalEffects`, deprecado en Qt6 pero aún empaquetado) lograría el mismo resultado visual **si** lo que está detrás es un color plano conocido (el marco) — alternativa más simple que `Shape` si el spike de `Shape` resulta problemático, documentada como plan B.

---

## 5. Mapeo componente actual → componente nuevo

| Hoy (Hito 004) | Pasa a ser | Nota |
|---|---|---|
| `Bar.qml` (PanelWindow horizontal top, 44/38px) | `Bar.qml` (PanelWindow vertical left, ancho `ShellConfig.bar.width`) + `Loader` por entry | Reescritura completa del archivo, mismo nombre |
| `Workspaces.qml` (Row horizontal, ancho animado) | `entries/Workspaces.qml` (Column vertical, alto del punto animado) | Eje de animación invertido, no solo rotado |
| `SystemCapsules.qml` (red+bt+batería+reloj en una Row) | Se separa: reloj → `entries/Clock.qml` (standalone, con spacer); red/bt/batería → `entries/StatusIcons.qml` (píldora vertical) | El reloj deja de compartir píldora con red/bt/batería (en el mockup son 2 píldoras separadas con el reloj entre medio) |
| `AppLaunchers.qml` (Discord/Spotify, click=foco/lanza) | `entries/Tray.qml` (píldora con Discord+GChat+Spotify, click izq=popout, click der=menú nativo) | Cambio de comportamiento, no solo de posición (ver §9 sobre si el foco de ventana se pierde) |
| `Capsule.qml` | Probablemente sigue existiendo como base interna de varios entries/popouts (su lógica de hover-proximidad/halo ya es genérica) | A confirmar en Fase 2 si se reusa tal cual o se bifurca |
| — (no existía) | `modules/frame/` | Nuevo — fondo+inset de wallpaper+exclusiones |
| — (no existía) | `modules/topTabs/ActiveWindowTab.qml` | Nuevo — requiere extender `Hypr.qml` con "cliente activo" |
| — (no existía) | `modules/topTabs/CloudCorner.qml` + `services/cloud/` | Nuevo |
| `NetworkMenu.qml` (hoy top-right dropdown) | `popouts/Network.qml` (nace de la barra) | Reubicación + restyle, misma fuente de datos (`Network.qml`/`Quickshell.Networking`) |
| — (no existía popout de batería) | `popouts/Battery.qml` | Nuevo (perfiles de energía — ¿via `powerprofilesctl`? a confirmar en Fase 6, no mencionado en ningún servicio existente) |
| — (no existía) | `popouts/Discord.qml`, `popouts/GoogleChat.qml` | Nuevos — filtran `NotifServer.history` por `appName` (fase 1, sin API) |
| — (no existía) | `popouts/Media.qml` | Nuevo — `Quickshell.Services.Mpris`, no usado hoy en ningún archivo (confirmar que el módulo está disponible en la versión de quickshell instalada, mismo tipo de verificación que ya se hizo para `Quickshell.Networking` en Hito 004 §25.9) |

---

## 6. Fases (checklist, un commit o más por fase — igual disciplina que Hito 004/005)

1. ~~Checkpoint del Hito 006~~ — **este documento.** Aprobado 2026-11-29, ver §8.
1.5 (ejecutada como "Fase 0.5"). ~~Spike aislado de esquinas cóncavas~~ — standalone, fuera de `modules/quickshell/`, probado con `qs -p`, sin rebuild. Ver §11. **Gate: no se avanza a la Fase 2 sin aprobación explícita de Jerimy viéndolo en su pantalla.**
2. `ShellConfig.qml` + generación desde `home.nix` (JSON) + tokens base. Sin impacto visual todavío (nada lo consume).
3. Marco (`modules/frame/`) + exclusiones Hyprland (gaps asimétricos, `exclusiveZone` de la barra) + retirar `Bar.qml` horizontal actual. **Punto de mayor riesgo de regresión visual** — sin barra nueva todavía, la pantalla queda temporalmente sin shell visible salvo el marco; verificar en vivo con `qs -p <copia>` antes de cualquier commit que toque `autostart.lua`.
4. Barra lateral por entries (Logo, Workspaces, Clock, Tray-vacío, StatusIcons, Power) — sin popouts funcionales todavía, solo layout+iconos+colores.
5. Pestaña central de ventana activa (`ActiveWindowTab.qml` + extensión de `Hypr.qml`).
6. Popouts de Red, Bluetooth, Batería (reusan servicios existentes salvo perfiles de energía, nuevo).
7. Tray + sus popouts (Discord, Google Chat con notificaciones vía `NotifServer`, Media vía Mpris).
8. Esquina Cloud (GCP y AWS) — `services/cloud/`, polling cada 5 min, `google-cloud-sdk`+`awscli2` a `home.packages`.
9. Actualizar este documento con qué quedó verificado con `nixos-rebuild build` y qué falta probar con `switch` — mismo cierre que todos los hitos anteriores.

---

## 7. Riesgos técnicos a validar temprano (antes de comprometerse al patrón en todo el shell)

1. **Esquinas cóncavas sin plugin nativo** (§4) — spike aislado con `QtQuick.Shapes`, ejecutándose ahora como Fase 0.5 (§11), con gate explícito de aprobación antes de construir el resto.
2. **Gaps asimétricos de Hyprland** (§3.1) — confirmar sintaxis real de `gaps_out` por lado en este fork Lua (0.55+) y si hay doble-conteo con el `exclusiveZone` de la barra, mismo tipo de gotcha que `margins.top` en Hito 004 §18.2.
3. **Fuentes Rubik / Material Symbols Rounded** — confirmado vía `nix search`: `pkgs.rubik` (2.200, "Rubik Font - 5 weight Roman + Italic family") y `pkgs.material-symbols` (4.0.0-unstable) existen directo en nixpkgs, sin fetchurl ni `google-fonts` completo. Van a `fonts.packages` en `configuration.nix` junto a `nerd-fonts.jetbrains-mono`/`font-awesome` ya existentes.
4. **`Quickshell.Services.Mpris`** — nunca importado en ningún archivo existente del repo; confirmar que el `quickshell` de nixpkgs instalado lo trae antes de comprometer `popouts/Media.qml` a esa API (mismo tipo de verificación que ya se hizo para `Quickshell.Networking`, que una nota vieja del repo decía erróneamente que no existía — Hito 004 §25.9).
5. **Menú nativo de tray al click derecho** (Discord/GChat/Spotify) — requiere acceso a `StatusNotifierItem`/`org.kde.StatusNotifierItem` por QML; no hay precedente en el repo (hoy Discord/Spotify no están en el tray de sistema vía QuickShell, son launchers de ventana). A investigar en Fase 7 si `Quickshell.Services.SystemTray` (o equivalente) expone esto, o si hace falta mantener un `nm-applet`-style spawneo externo para el menú nativo específicamente.
6. **Perfiles de energía — backend decidido (§8.5), falta verificar convivencia con `tlp`.** `power-profiles-daemon`+`powerprofilesctl` confirmado como la vía — pendiente de Fase 6: `grep` real de `tlp` en `configuration.nix`/`home.nix` antes de habilitar el servicio (ambos pelean por el mismo D-Bus name de gestión de energía).

---

## 8. Decisiones de Jerimy sobre las preguntas abiertas (resuelto 2026-11-29)

### 8.1 Destino de `Dashboard.qml` — se mantiene, solo cambia el trigger

**No se toca ni se borra en este hito.** Sigue abriendo con `SUPER+SHIFT+B` (keybind intacto). Lo único que cambia: pierde el disparador que vivía en la barra horizontal vieja (hover sobre `surface`/clic en la cápsula del reloj, `Bar.qml` líneas 67-82 y `SystemCapsules.qml` reloj) — ese trigger desaparece junto con la barra horizontal, sin reemplazo por ahora. Ningún archivo de `services/` que `Dashboard.qml` consuma se toca.

**Dato nuevo para el roadmap, no para este hito:** Hito 007 reemplaza `Dashboard.qml` por un diseño nuevo (agenda de Google Calendar + clima + 3 toggles) que sale de la pestaña superior central (`ActiveWindowTab`/`topTabs`) en vez de la barra. Implicancia para Hito 006: no vale la pena invertir en un trigger nuevo "bonito" para el Dashboard actual si va a reemplazarse pronto — alcanza con dejarlo huérfano de trigger visual y confiar en el keybind.

### 8.2 `WallpaperPickerPopup.qml` y `HdmiMenu.qml`

- **`WallpaperPickerPopup.qml`:** sin cambios, sigue con `SUPER+CTRL+W`. (Nota de roadmap, no de este hito: más adelante pasa al launcher.)
- **`HdmiMenu.qml`:** se mantiene, pero gana una entrada visual nueva: un ícono `monitor` en la píldora de `StatusIcons` (junto a wifi/bluetooth/batería), **visible solo cuando `Hdmi.connected`** — mismo criterio de visibilidad condicional que la cápsula HDMI de hoy (`SystemCapsules.qml`, `visible: Hdmi.connected`). Al tocarlo, abre el menú HDMI como popout que nace del marco (mismas esquinas cóncavas, mismo patrón que el popout de red) — ya no top-right dropdown.

### 8.3 Power — se mantiene el panel de 5 acciones, solo se reubica

El panel actual de `PowerMenu.qml` (5 `ActionButton` con hold-to-confirm de 600ms, arco de progreso radial) **se conserva sin cambios de lógica**. Lo único que cambia es de dónde nace: pasa de ser un dropdown top-right independiente a un popout que nace del botón Power de la barra (último entry, abajo del todo), con el mismo estilo de esquina cóncava que el resto de los popouts del marco. `SUPER+CTRL+Q` (exit directo sin confirmación) y `XF86PowerOff` siguen disparando exactamente lo mismo que hoy.

### 8.4 Tray — tres gestos de click distintos

- **Clic izquierdo:** abre el popout (estado/mensajes/mentions, según la app).
- **Dentro del popout:** un botón "Abrir Discord"/"Abrir Spotify" que reusa la lógica de `app-toggle` que ya existe hoy (enfoca la ventana si corre, la lanza si no) — mismo script, ahora disparado desde un botón del popout en vez de directo desde el ícono de la barra.
- **Clic medio:** atajo directo, mismo `app-toggle` sin pasar por el popout — para quien quiere el comportamiento de hoy (foco/lanza instantáneo) sin un paso intermedio.
- **Clic derecho:** menú nativo del tray (`StatusNotifierItem`) — sigue pendiente de investigación en Fase 7 si `Quickshell.Services.SystemTray` (o equivalente) lo expone; no resuelto por esta decisión, solo confirmado que es el comportamiento querido.

### 8.5 Perfiles de energía — `power-profiles-daemon`

Backend confirmado: `services.power-profiles-daemon.enable = true;` en `configuration.nix`, leído/cambiado vía `powerprofilesctl` (mismo patrón `Process`+`Timer` que ya usan `Network.qml`/`SystemStats.qml`). **Antes de activarlo, Fase 6 debe verificar que no haya `tlp` instalado/habilitado** — ambos servicios pelean por el mismo D-Bus name y gestión de gobernadores de CPU; si `tlp` apareciera en `configuration.nix`/`home.nix`, hay que decidir cuál de los dos se queda antes de tocar nada (no asumido, a confirmar con grep real en Fase 6). Si `powerprofilesctl` no responde (servicio no activo todavía, por ejemplo antes del próximo `switch`), el popout de batería **oculta la fila de perfiles** en vez de mostrarla con datos falsos o rota — mismo criterio que ya usa `PerformanceGauges.qml` con la GPU cuando `nvidia-smi` falla (Hito 004 §20.1: "se trata como null/N/A explícitamente, sin forzar").

### 8.6 Esquinas cóncavas — aprobado como Fase 0.5, spike aislado antes de construir nada más

Plan A (`QtQuick.Shapes`) aprobado, pero con un gate explícito: antes de escribir cualquier archivo dentro de `modules/quickshell/` para este hito, se construye un **spike standalone** (fuera del árbol real, no wireado a `shell.qml`) que solo demuestra la técnica — un marco + un popout con esquinas cóncavas — probado con `qs -p <ruta-del-spike>`, **sin `nixos-rebuild`**. Jerimy lo revisa en su pantalla antes de dar luz verde a seguir. Si falla visualmente, cae a Plan B (`RadialGradient` de `Qt5Compat.GraphicalEffects`) y se avisa antes de continuar — no se decide en silencio. Ver §11 para el detalle del spike construido y qué revisar.

---

## 9. Verificación — qué se podrá confirmar con `build` y qué necesita `switch` (anticipado, mismo patrón que Hitos anteriores)

- `nixos-rebuild build --flake .#laptop` valida únicamente el lado Nix (opciones de `home.nix`, que los paquetes nuevos — `google-cloud-sdk`, `awscli2`, fuentes — existen y resuelven). **No valida QML** — igual que en todos los hitos anteriores, la verificación visual real se hace con `qs -p <copia aislada>` contra la sesión Hyprland real, con offsets temporales para no confundir instancia de prueba vs. producción (técnica ya establecida, ver Hito 004 §14.1/§21.4/§23.8).
- Nadie en ninguna sesión de este repo ha tenido `sudo` interactivo — si este patrón se repite, cada fase se verifica con `build`+`qs -p` en vivo, y el `nixos-rebuild switch` real (cambio de `autostart.lua` para que el marco/barra nuevos sean lo que realmente arranca) queda pendiente de que Jerimy lo corra con su contraseña, igual que todo Hito 004/005.
- **Riesgo explícito de la Fase 3** (retirar la barra horizontal actual): si se edita `autostart.lua` antes de que la barra nueva esté funcional, y Hyprland se reinicia antes del próximo `switch`, el usuario se queda sin ningún shell — mismo riesgo ya evitado con ML4W (Hito 003) y ya documentado como lección en Hito 004 §5. Se mantendrá `autostart.lua` apuntando a la versión vieja hasta que la barra nueva esté completa y verificada en vivo (Fases 3-7), y solo se hace el cambio de autostart al final, en un commit propio, fácil de revertir.

---

## 11. Fase 0.5 — Spike de esquinas cóncavas (ejecutado, pendiente de tu aprobación)

**Ubicación (no versionada, fuera del repo a propósito):** `/tmp/claude-1000/-home-jerimy-system-nixos/6d60f6c1-9428-46da-be59-127e27d9b79f/scratchpad/concave-spike/` — dos archivos, `shell.qml` (marco + barra simulada + un popout de ejemplo) y `ConcaveCorner.qml` (el componente reusable). Standalone: no importa nada de `modules/quickshell/`, no toca `shell.qml` real, corre como `FloatingWindow` normal (no layer-shell) para no arriesgar la sesión real ni el tiling de Hyprland mientras se prueba.

**Para probarlo vos mismo:**
```bash
qs -p /tmp/claude-1000/-home-jerimy-system-nixos/6d60f6c1-9428-46da-be59-127e27d9b79f/scratchpad/concave-spike
```
(o seguí usando la instancia que ya dejé corriendo — buscala con `hyprctl clients -j | jq '.[] | select(.class=="org.quickshell")'`, debería verse una ventana flotante de ~660×700 titulada "Spike Hito 006 — esquinas concavas"). Para cerrarla: enfocala y `SUPER+Q`, o `pkill -f "qs -p.*concave-spike"`.

**Qué mirar:** la ventana muestra el marco oscuro (bg `#110f17`), el wallpaper-placeholder redondeado (inset `B=10`, radio `R=25`) y una franja angosta a la izquierda simulando la barra (`W=48`, con un asterisco como logo). A la derecha de la barra, un popout rectangular de ejemplo ("Popout de Red") nace directo del borde derecho de la barra — **fijate en sus esquinas superior-izquierda e inferior-izquierda**: en vez de un ángulo recto de 90°, deberías ver una curva cóncava suave (un "mordisco" redondeado) que hace que el popout se vea soldado a la barra en vez de una ventana cuadrada pegada al lado.

**Resultado de mi propia verificación en vivo (antes de pedirte que mires, para no hacerte revisar algo roto):** lancé el spike con `qs -p`, lo encontré en `hyprctl clients -j` (mapeó como ventana normal, clase `org.quickshell`), le saqué una captura con `grim` acotada a su geometría exacta, y recorté/amplié 500% ambas costuras (arriba y abajo) con `magick`. **La curva cóncava se ve limpia, sin artefactos de aliasing ni huecos** — confirmado con dos filtros de reescalado distintos (uno exagera pixelado a propósito para inspeccionar el trazo, el otro reescala suave para ver cómo se vería realmente en pantalla). Geometría confirmada correcta en las 4 variantes de esquina (`tl`/`tr`/`bl`/`br`) por derivación analítica antes de escribir el código (ver comentarios en `ConcaveCorner.qml`), y las 2 usadas en este spike (`tr` arriba, `br` abajo) se ven exactamente donde deberían.

**Conclusión: Plan A (`QtQuick.Shapes`, sin plugin nativo) funciona.** No hizo falta caer al plan B (`RadialGradient`). La técnica queda lista para reusarse en Fase 3 (marco), Fase 5 (pestaña activa), Fase 3.5-8 (todos los popouts) y la esquina Cloud — siempre la misma `ConcaveCorner.qml`, parametrizada por `size`/`fillColor`/`corner`.

**Pendiente de vos:** confirmar que se ve igual de limpio en tu pantalla real (yo solo pude verificarlo con capturas `grim`, no con tus ojos) antes de que arranque la Fase 2. Si decís que sí, sigo con `ShellConfig.qml`. Si ves algo raro (aliasing, un hueco, un color que no pega), decímelo con el detalle que puedas y ajusto antes de construir nada más encima.

### 11.1 Aprobado — ronda de feedback (mismo día)

Jerimy aprobó la curva en su pantalla y pidió 2 ajustes antes de pasar a Fase 2:

1. **Borde del popout retirado.** El spike tenía `border.width: 1` en el popout de ejemplo — visible como una línea recta justo en la costura con la barra y con los mosaicos de `ConcaveCorner`, rompiendo la ilusión de superficie continua. Quitado (`border.width: 0`). **Regla que queda fijada para el resto del hito:** cualquier panel/popout que se suelde al marco vía `ConcaveCorner` debe compartir el mismo `fillColor` exacto con sus mosaicos de esquina y **no llevar borde/stroke propio en el lado de la unión** (idealmente en todo el contorno, para no tener que decidir "qué lado sí/no" panel por panel) — documentado también como comentario en el propio componente.
2. **`ConcaveCorner.qml` promovido del spike (`/tmp`, se pierde al reiniciar) al árbol real:** `modules/quickshell/components/ConcaveCorner.qml`. Contenido idéntico al verificado en el spike, solo se actualizó el comentario de cabecera para dejar de hablar en términos de "spike" (ya es la pieza reusable definitiva) y se agregó la regla del punto 1 como comentario in-situ. `modules/quickshell/components/` es carpeta nueva — no existía ningún componente transversal (fuera de `services/`) compartido entre `bar/`/`dashboard/`/`powermenu/` antes de este hito.

---

## 12. Fase 2 — ShellConfig.qml (completa, verificada con `build`)

`modules/quickshell/config/ShellConfig.qml` (singleton, propiedades planas con defaults — ver cabecera del archivo para por qué no son `QtObject` anidados) + `shellConfig` en `home.nix`, generado a `config/shell-config.json` vía una derivación nueva `quickshellModule` que fusiona el árbol estático de `modules/quickshell/` con el JSON. Necesaria porque `xdg.configFile` no admite symlinkear el directorio completo Y manejar un archivo suelto adentro al mismo tiempo (mismo patrón que `applicationsMenu`, ya existente en el archivo). Sin impacto visual en esta fase — nada consume `ShellConfig` todavía (lo hace `Frame`/`FrameExclusions` recién en la Fase 3).

Verificado con `nixos-rebuild build --flake .#laptop` (confirmado de verdad: `Done. La nueva configuración es .../nixos-system-laptop-...`, y `./result` apuntando a ese store path nuevo, no al symlink viejo — la primera corrida se había reportado como "pasó" por error, el exit code real era el de `tail`, no el de `nixos-rebuild`, en una tubería sin `pipefail`; corregido revisando el log completo antes de confirmar). Commit `83bf5a3`.

---

## 13. Fase 3 — Marco (frame) + exclusiones Hyprland, retira la barra horizontal (completa, en espera del `switch` real)

### 13.1 Qué se construyó

- **`modules/quickshell/modules/frame/Frame.qml`**: una `PanelWindow` fullscreen por pantalla (vía `Variants` sobre `Quickshell.screens`, mismo patrón que `Bar.qml`), compuesta de 4 franjas rectas (arriba/abajo/derecha = `ShellConfig.borderThickness`, izquierda = `ShellConfig.barWidth`) + 4 mosaicos `ConcaveCorner` (reusados de la Fase 0.5 sin modificar) en las 4 esquinas del hueco rectangular que esas franjas dejan sin pintar — ver el archivo para la derivación geométrica completa de posición/orientación de cada mosaico. Color: `Theme.tintSurface(Theme.surface, Theme.activeAccent, 0.6)`, el mismo que ya usa `Bar.qml` hoy, así que el marco sigue el acento por workspace igual que el resto del shell.
- **`modules/quickshell/modules/frame/FrameExclusions.qml`**: 4 `PanelWindow` invisibles (1×1, sin pintar nada) por pantalla, cada una anclada a un solo borde con su propio `exclusiveZone` (izquierda=`barWidth`, resto=`thickness`) — evita la ambigüedad de un único `PanelWindow` anclado a los 4 bordes a la vez con un solo valor de `exclusiveZone`.
- **`shell.qml`**: se retira `Bar {}` de la instanciación, se agregan `FrameExclusions {}` y `Frame {}`. Los archivos de `modules/bar/` (`Workspaces.qml`, `SystemCapsules.qml`, `AppLaunchers.qml`, `Capsule.qml`) **no se borran** — quedan como código muerto de referencia hasta que su lógica se migre a `modules/bar/entries/` en la Fase 4.

### 13.2 Dos bugs reales encontrados en vivo (no en revisión de código)

Metodología: `qs -p modules/quickshell` contra la sesión Hyprland real (mismo patrón que todo Hito 004/005), geometría confirmada con `hyprctl clients -j`/`hyprctl layers`, verificación visual con capturas `grim` + recortes `magick` a 300-500%, instancia de prueba siempre matada por PID exacto al final (nunca por nombre — lección de Hito 004 §14.2) para no arriesgar la sesión real.

1. **`WlrLayer.Background` dejaba el marco completamente invisible.** Hipótesis inicial (documentada en un comentario del propio archivo antes de probar): el marco debía ir en la capa `Background` para quedar "detrás" de las ventanas normales. En la práctica, el wallpaper real (`awww`, namespace `awww-daemon`, también en `Background`) quedó por ENCIMA del marco en el stacking de Hyprland entre dos clientes de la misma capa (orden no definido por el protocolo wlr-layer-shell) — confirmado con una captura real donde el marco era invisible, tapado por el wallpaper cream/claro de fondo. Fix: quitar el `WlrLayershell.layer` explícito y dejar la capa por defecto (`Top`), igual que **todas** las demás superficies de este shell (`Bar`/`Dashboard`/notificaciones, ninguna fija `layer`) — no hacía falta estar detrás de las ventanas normales en absoluto, alcanza con que las franjas del marco nunca se superpongan con el hueco donde Hyprland tilea.
2. **Sin `WlrLayershell.exclusionMode: ExclusionMode.Ignore`, Hyprland encogía la propia ventana del marco.** Confirmado con `hyprctl layers`: la ventana de `Frame.qml` aparecía con geometría `48,48 1308×710` en vez de `0,0 1366×768` — Hyprland la estaba tratando como un "consumidor" de espacio tileable más, agachándose para no superponerse con las `exclusiveZone` de `FrameExclusions` (¡las suyas propias!) y de la barra vieja. El marco es pura decoración visual, nunca debería competir por espacio — `ExclusionMode.Ignore` (encontrado en los `.qmltypes` de quickshell 0.3.0, `Quickshell._Window`, valores `Normal`/`Ignore`/`Auto`) fuerza que ocupe su geometría solicitada completa sin importar otras reservas. Nota técnica: la propiedad bare `exclusionMode` (sin prefijo) existe en `PanelWindow` pero no tuvo efecto — hace falta el prefijo `WlrLayershell.exclusionMode` (la propiedad adjunta específica de Wayland), igual que ya pasaba con `keyboardFocus` en el resto del shell.
3. **Bug adicional, no de QML sino de la derivación Nix** (ver §12): `quickshellModule` fallaba en `nixos-rebuild build` con `Permission denied` al copiar `shell-config.json` — `cp -r` desde un store path de solo lectura preserva el modo de archivo/directorio de la fuente, dejando `$out` sin permiso de escritura. Fix: `chmod -R u+w $out` entre el `cp -r` y el `cp` del JSON.

### 13.3 Verificación

- **`nixos-rebuild build --flake .#laptop`**: limpio tras el fix de permisos (`Done`, nueva generación `3cji2qjk...`), confirmado con el log completo (no solo el exit code) y `./result` apuntando al store path nuevo.
- **Geometría de exclusión confirmada en vivo**: con la barra vieja (producción, `pid 2390`, `exclusiveZone` 38 arriba) y mi instancia de prueba corriendo a la vez, una ventana real (`foot`) pasó de `[15,53] 1336×700` a `[63,63] 1278×680` — desplazamiento de `+48` en x (mi reserva izquierda) y `+10` en y (mi reserva superior, sumada a los 38 ya reservados por la barra vieja), encogimiento de `58`×`20` (48+10 / 10+10). Matemática exacta, no aproximada.
- **Marco visualmente limpio**: capturas `grim` confirman franja opaca de ancho visiblemente mayor a la izquierda (48px) que arriba/derecha/abajo (10px), sin fuga de wallpaper, con las 4 esquinas del hueco redondeadas sin artefactos (mismo `ConcaveCorner` ya verificado en la Fase 0.5, reusado sin cambios).
- **Sesión real intacta**: instancia de prueba matada por PID exacto (`1339997`) al terminar — geometría de las ventanas reales (`foot`, `firefox`) confirmada de vuelta a sus valores originales tras el kill.
- **No verificado todavía (requiere tu `switch` real):** cómo se ve el marco cuando es la ÚNICA superficie de shell activa (sin la barra vieja superpuesta, que solo desaparece cuando vos corras `nix-rebuild-fast` y Hyprland relance `qs` desde el store) — ver más abajo qué revisar.

### 13.4 Qué correr vos y qué revisar en pantalla

1. **Comando:** `nix-rebuild-fast` (el alias que ya usás siempre, `sudo nixos-rebuild switch --flake ~/system/nixos/#laptop`) — pide tu contraseña real, no lo corrí yo.
2. **Qué vas a ver, esperado y correcto para esta fase (no es un bug):**
   - Un marco de color oscuro (tono lavanda/acento, el mismo que ya tenía la barra vieja) rodeando toda la pantalla, más grueso a la izquierda (~48px) que arriba/derecha/abajo (~10px), con las 4 esquinas del hueco central redondeadas.
   - **Sin ninguna barra visible** — ni la horizontal vieja (se retiró), ni la nueva lateral (llega en la Fase 4). Esto es intencional y esperado en este punto exacto del hito, no un error — el checkpoint ya lo anticipaba (§6, nota de riesgo de la Fase 3). Todavía podés cambiar de workspace con `SUPER+1..9`, abrir apps con tus binds de siempre, etc. — nada de eso depende de la barra visual.
   - Las ventanas (terminal, Firefox, lo que tengas abierto) deberían verse con un margen de ~48px a la izquierda y ~10px en los otros 3 lados respecto al borde de pantalla, sin invadir el marco.
3. **Qué revisar específicamente:**
   - ¿El marco se ve opaco y limpio, sin que el wallpaper se filtre por ningún lado del borde?
   - ¿Las esquinas redondeadas se ven suaves, sin pixelado ni huecos?
   - ¿Las ventanas reales respetan el margen (no quedan pegadas al borde de pantalla, no quedan debajo del marco)?
   - ¿Cambiar de workspace (`SUPER+1..9`) sigue andando bien, con el wallpaper/acento cambiando como siempre?

### 13.5 Cómo volver atrás si algo se ve mal

- **Sin tocar nada del store todavía (más simple):** si `switch` recién corrió y algo se ve mal, `sudo nixos-rebuild switch --rollback` vuelve a la generación anterior (la que tenías antes de este `switch`, con la barra horizontal vieja intacta) — no requiere tocar el repo ni git para nada, es instantáneo.
- **Si preferís revertir el cambio en el repo** (por ejemplo si querés seguir iterando desde acá pero sin estos commits): `git revert 76e2aa3` (Fase 3) y, si hiciera falta, también `git revert 83bf5a3` (Fase 2) — ambos son commits autocontenidos, revertibles independientemente. Tras el revert, un `nix-rebuild-fast` nuevo vuelve a dejarte con la barra horizontal de Hito 004 funcionando.
- **Ambas vías son seguras de combinar**: podés hacer el rollback de generación ahora mismo para seguir trabajando sin presión, y decidir con calma después si el revert de commits hace falta o si el fix es chico y seguimos adelante.

---

## 14. Fase 3 — feedback post-switch (color del marco + regla de comentarios)

Jerimy confirmó marco y márgenes correctos tras el switch real. Dos items:

1. **Marco verde oliva/café.** El token era `Theme.tintSurface(Theme.surface, Theme.activeAccent, 0.6)` — mezclaba el acento matugen-derivado (naranja, `#ff9070` para el wallpaper activo) a muy baja luminosidad. El mockup usa fondo plano (`t.bg`), sin mezclar acento en superficies base. Fix: `frameColor: Theme.surface` directo (commit `3e06092`).
2. **Git tree dirty.** El cambio de firewall IoT (pre-existente, ajeno a este hito) seguía sin commitear. Se movió a `master` (commit `14a08fa`), no a esta rama.

Regla nueva adoptada desde esta sesión: **sin comentarios en código** (QML/Nix/Lua/shell) — ver `CLAUDE.md` en la raíz del repo. Los comentarios ya escritos en este hito se retiraron (commit `f785d8f`); el porqué de cada decisión vive solo en este documento de ahora en más.

---

## 15. Fase 4 — Barra lateral por entries (completa, en espera del `switch` real)

### 15.1 Qué se construyó

- `ShellConfig.barEntries` (`["Logo","Workspaces","Clock","Tray","StatusIcons","Power"]`) recorrido por un `Repeater`+`Loader` dinámico en `Bar.qml` — agregar/quitar/reordenar módulos es un cambio en `home.nix`, no en QML.
- `modules/bar/entries/`: `Logo.qml`, `Workspaces.qml` (píldora vertical, punto activo crece en alto 8→26px en vez de ancho), `Clock.qml` (HH/MM JetBrains Mono + línea de acento + día, `Layout.fillHeight` propio), `Tray.qml` (Discord/Google Chat/Spotify), `StatusIcons.qml` (wifi/HDMI condicional/bluetooth/batería), `Power.qml`.
- `components/IconButton.qml`: botón circular reusado por Tray/StatusIcons/Power, con señales `clicked`/`middleClicked`/`rightClicked` (esquema de 3 clics del Tray, decisión §8.4).
- Íconos: Material Symbols Rounded por **codepoint PUA directo** (`\u{XXXX}`), no por ligadura de texto — ver §15.3. Fuentes `rubik`+`material-symbols` agregadas a `fonts.packages`.
- Se retiran (borran, no solo desinstancian) `modules/bar/{AppLaunchers,Capsule,SystemCapsules,Workspaces}.qml` — su lógica ya migró a `entries/`. `CircularGauge.qml` se mantiene (lo usa `PerformanceGauges.qml` del Dashboard).
- `Theme.qml` gana `discord`/`googleChat`/`spotify`/`textOnDanger`/`fontUI`/`fontIcons`; `danger` pasó de `#f38ba8` a `#ff6b8b` (tabla del mockup).

### 15.2 Bugs reales encontrados en vivo

1. **`Frame` tapaba los íconos de la barra por completo.** `Frame` y `Bar` son `PanelWindow` separadas en la misma capa (Top); Hyprland apiló `Frame` encima, y su franja izquierda opaca escondía todo lo que `Bar` dibujaba debajo. Fix: se quitó la franja izquierda de `Frame.qml` — `Bar.qml` pinta su propio fondo (mismo `Theme.surface`) y es la única dueña visual de esa franja.
2. **`Bar` se encogía igual que `Frame` en la Fase 3.** Mismo bug de `exclusionMode`: sin `WlrLayershell.exclusionMode: ExclusionMode.Ignore`, Hyprland la corría a `x=96` (dos reservas de 48px acumuladas — la de producción + la de la propia barra). Mismo fix que Frame.qml.
3. **Los íconos de Material Symbols mostraban el texto literal** (“wifi”, “forum”, etc.) en vez del glifo. Se probó `font.features` con `liga`/`dlig` (no tuvo efecto) y con `rlig`/`rclt` (las features reales del GSUB de la fuente, confirmadas con `fonttools`/`ttx` — tampoco tuvieron efecto, Qt no las aplica). Fix real: usar el **codepoint Unicode PUA directo** de cada glifo (ej. `wifi` = `U+E63E`), extraído del `cmap` de la fuente con `ttx`. Verificado independientemente renderizando el `.ttf` directo con ImageMagick (`-font <ruta> label:...`): snowflake/wifi/power confirmados pixel a pixel, sin pasar por fontconfig.

### 15.3 Limitación de esta verificación — fontconfig

Los glifos correctos **no se pudieron ver en la prueba en vivo** (`qs -p`) porque `material-symbols`/`rubik` recién se agregaron a `fonts.packages` — fontconfig no los registra hasta un `switch` real, así que Qt cae a una fuente de reemplazo cualquiera en esos codepoints (de ahí los símbolos random de la captura de esta ronda). El código está verificado correcto por dos vías independientes (cmap de la fuente + render directo del `.ttf`), pero falta la confirmación visual final post-switch.

### 15.4 Qué correr vos y qué revisar en pantalla

1. **Comando:** `nix-rebuild-fast`.
2. **Qué revisar:**
   - Barra lateral visible a la izquierda, con: copo de nieve arriba, píldora de workspaces (el activo se alarga verticalmente), reloj centrado (HH/MM + línea + día), píldora de Discord/Google Chat/Spotify, píldora de wifi/bluetooth/batería (+ ícono de monitor solo si hay HDMI conectado), botón de power al fondo.
   - **Los íconos deben verse como símbolos reales** (copo de nieve, wifi, etc.), no como texto ni como símbolos random — si siguen mal, avisame (sería indicio de que `rubik`/`material-symbols` no se instalaron bien).
   - Click en wifi/bluetooth abre sus paneles de siempre; click en power abre el menú de 5 acciones (sigue en su posición top-right de siempre, todavía no se reubicó — eso es trabajo de popouts, no de esta fase).
   - Clic medio en Discord/Spotify enfoca/lanza la app (atajo directo). Clic izquierdo en Tray no hace nada todavía (placeholder, llega en la Fase 7).
3. **Pendiente, no bloqueante:** no hay ningún disparador para `NotificationCenter` en la barra nueva (el bell icon de Hito 004 no estaba en el mockup aprobado) — ¿querés un atajo de teclado para abrirlo mientras tanto, o lo dejamos para cuando se diseñen los popouts?

### 15.5 Cómo volver atrás

- `sudo nixos-rebuild switch --rollback` — vuelve a la generación anterior (con el marco de la Fase 3 pero sin barra, o sin marco si rollback 2 veces).
- `git revert e94894b` (Fase 4) — deja el marco de la Fase 3 sin barra. Sumar `git revert 3e06092` si también se quiere revertir el fix de color (no recomendado, ese ya está aprobado).

---

## 16. Fase 4 — bug crítico de input y atajo de notificaciones

Íconos confirmados correctos tras el switch. Bug reportado: clic y selección de texto no funcionaban dentro de ninguna ventana (teclado sí, fullscreen sí) — `Frame.qml` cubre toda la pantalla sin `mask`, así que su input region por defecto es la pantalla completa y se come todos los clics aunque el hueco central sea visualmente transparente.

Fix: `mask: Region { ... }` con un rect por franja (top/right/bottom) + uno por cada esquina cóncava del hueco — mismo patrón que `modules/drawers/Regions.qml` de caelestia-dots/shell. Verificado con `WAYLAND_DEBUG=1`: el `wl_surface.set_input_region` real queda exactamente del tamaño de esas franjas, sin nada sobre el hueco. Commit `978e6dd`.

`SUPER+N` ahora abre `NotificationCenter` (decisión de Jerimy — sin trigger en la barra hasta que se diseñen los popouts). Commit `fd464ed`.

### Cómo verificar

1. `nix-rebuild-fast`.
2. Confirmar que ahora SÍ se puede hacer clic y seleccionar texto dentro de una ventana normal (foot, firefox) sin estar en fullscreen.
3. Confirmar que los íconos/clicks de la barra lateral y los popouts existentes (red, bluetooth, power) siguen funcionando igual que antes.
4. `SUPER+N` abre/cierra el centro de notificaciones.

### Rollback

`sudo nixos-rebuild switch --rollback`, o `git revert fd464ed 978e6dd`.

## 17. Fase 5 — pestaña central de ventana activa (completa)

`ActiveWindowTab.qml` (`modules/topTabs/`): ícono real + `class` de Hyprland, centrada en el área de wallpaper, esquinas cóncavas hacia el marco, "Escritorio" sin ventana enfocada. `Hypr.qml` gana `activeClient` (`hyprctl activewindow -j`). `mask: Region` aplicada desde el inicio (misma lección de la Fase 4) — verificada con `WAYLAND_DEBUG=1`, se angosta junto con el ancho real de la tarjeta.

Verificado en vivo: ícono real de `foot`, fallback "Escritorio" correcto al cambiar a un workspace vacío y volver. `nixos-rebuild build` limpio. Commit `ae76ea5`.

### Cómo verificar

1. `nix-rebuild-fast`.
2. Confirmar la pestaña arriba-centro: ícono + nombre de la app enfocada, esquinas bien soldadas al marco.
3. Cambiar de ventana/app y confirmar que el texto/ícono se actualiza.
4. Ir a un workspace vacío y confirmar que dice "Escritorio".
5. Confirmar que un clic justo debajo/al lado de la pestaña (fuera de la tarjeta) sigue llegando a la ventana real, no a la pestaña.

### Rollback

`sudo nixos-rebuild switch --rollback`, o `git revert ae76ea5`.

## 18. Fase 6 — popouts de red, bluetooth y batería (completa)

`PopoutFrame.qml` (`modules/bar/popouts/`): base compartida (anclaje full-height, mask, 2 esquinas cóncavas, animación, cierre por click afuera) — evita repetir la lógica de mask que ya causó 2 bugs reales en fases anteriores. `Network.qml` adapta el `NetworkMenu.qml` de Hito 004 (retirado); `Bluetooth.qml` y `Battery.qml` son nuevos. `PowerProfiles.qml` (servicio nuevo, `powerprofilesctl`) oculta la fila de perfiles si el servicio no responde — confirmado sin `tlp` en el repo antes de habilitar `services.power-profiles-daemon`.

`UiState.qml` refactorizado a un solo `openPanel: string` (antes 8+ booleanos con listas manuales de exclusión mutua por función) — mismas propiedades públicas, ahora `readonly`/derivadas, sin cambios en los consumidores existentes.

Bug real corregido en vivo: el popout de red se posicionaba con `cardTop` negativo (lista de redes sin límite de alto empujaba la tarjeta fuera de pantalla) — faltaba el `Flickable` con tope de alto que sí tenía el `NetworkMenu.qml` original. Restaurado + clamp defensivo en `PopoutFrame.qml`.

Verificado con `qs -p`: los 3 popouts muestran datos reales (redes WiFi del entorno, dispositivos Bluetooth emparejados, batería real al 37% cargando), `WAYLAND_DEBUG=1` confirma mask acotada a la tarjeta en los 3. Commit `f0a1b58`.

**Pendiente, no bloqueante:** `HdmiMenu.qml` sigue con el dropdown top-right viejo — la decisión §8.2 pedía el mismo estilo de popout que wifi; no se hizo en esta fase (fuera del scope original de Fase 6). ¿Lo hago ahora como ajuste rápido, o lo dejamos para una pasada de pulido aparte?

### Cómo verificar

1. `nix-rebuild-fast`.
2. Click en wifi/bluetooth/batería en la barra: cada uno abre su popout naciendo de la barra, con esquinas cóncavas.
3. Red: lista real de WiFi, conectar a una red abierta, toggle ON/OFF.
4. Bluetooth: lista de dispositivos emparejados, "Buscar dispositivos".
5. Batería: porcentaje real + barra; fila de perfiles de energía visible (powerprofilesctl ya instalado tras el switch) — probar cambiar de perfil.
6. Confirmar que abrir uno cierra cualquier otro panel que estuviera abierto (dashboard, power menu, etc.).

### Rollback

`sudo nixos-rebuild switch --rollback`, o `git revert f0a1b58`.

## 19. Fase 7 — tray y sus popouts: Discord, Google Chat, Media (completa)

`Discord.qml`/`GoogleChat.qml` filtran `NotifServer.history` por `appName` (fase 1, sin API, tal como pedía el brief original) — lista real de notificaciones + contador, sin inventar presencia/estado "en línea" que no existe. Discord suma mic/salida (`Volume.toggleSourceMuted`/`toggleSinkMuted`, nuevos en `Volume.qml`) y "Abrir Discord" (`app-toggle`). Google Chat suma "Abrir Google Chat" (`firefox` a `chat.google.com`) — sin vista de hilo/respuesta, diferido a Fase 2 explícitamente por el brief. `Media.qml` usa `Quickshell.Services.Mpris` (jugador activo: el que esté reproduciendo, si no el primero de la lista), con el botón play transformando forma+ícono al pausar.

`Tray.qml`: clic izquierdo abre el popout; clic medio sigue siendo el atajo directo (`app-toggle`) para Discord/Spotify; clic derecho (menú nativo) queda pendiente de `Quickshell.Services.SystemTray` — no implementado todavía (confirmado disponible en los `.qmltypes` de esta versión, ver §7 de riesgos técnicos).

**Filtro de Google Chat sin verificar con datos reales:** no hay forma de confirmar en este entorno qué `appName` real llegaría de una notificación de Google Chat (típicamente vía navegador, no una app nativa) — el filtro actual busca "chat.google.com" o "google chat" en `appName`+`summary`+`body` como heurística razonable, pero **necesita confirmación con una notificación real** la primera vez que llegue una.

Verificado con `qs -p`: Discord/GoogleChat muestran "sin notificaciones"/"sin conversaciones nuevas" correctamente (datos reales, ninguna notificación de esas apps en este momento), Media muestra "Nada reproduciendo". Exclusión mutua confirmada dentro del mismo proceso. `WAYLAND_DEBUG=1` confirma mask acotada en los 3. Commit `7da32a6`.

## 20. Fase 8 — esquina Cloud: GCP y AWS (completa)

`CloudGcp.qml`/`CloudAws.qml` (`services/cloud/`) con la interfaz común del brief (`status`/`account`/`profiles`/`current`/`activate`/`openTerminal`/`renew`). `minutesLeft` queda en `-1` (sin mostrar un conteo) en vez de inventar un número — ninguna CLI da la expiración del token directo sin decodificarlo, y este proyecto no fabrica datos que no puede respaldar (mismo criterio que `PowerProfiles.available` en la Fase 6).

`CloudCorner.qml` (`modules/topTabs/`): una sola tarjeta top-right con altura animada (mismo mecanismo que `PopoutFrame`) — los chips GCP/AWS con punto de estado son la cabecera de la misma tarjeta que se expande, no una forma separada superpuesta (así lo resuelve el mockup, confirmado releyendo su estructura real antes de construir). `google-cloud-sdk`+`awscli2` agregados a `home.packages`.

Verificado con `qs -p`: chips con punto rojo (CLIs no instaladas todavía en este entorno de prueba — estado "Desconocida", no roto), parseo real de `~/.aws/config` confirmado (encontró el perfil "default" real). `WAYLAND_DEBUG=1` confirma mask acotada. `nixos-rebuild build` limpio, incluyendo la descarga real de `google-cloud-sdk`/`awscli2`. Commit `592e1ab`.

### Cómo verificar (Fases 7 y 8 juntas)

1. `nix-rebuild-fast` (primera vez que se instalan `google-cloud-sdk`/`awscli2`, puede tardar un poco más de lo habitual).
2. **Tray:** clic en Discord → popout con notificaciones reales (o "Sin notificaciones"), mic/salida, "Abrir Discord". Clic en Google Chat → lista o "Sin conversaciones nuevas", "Abrir Google Chat". Clic en Spotify → popout de Media (reproducí algo para confirmar carátula/progreso/controles; el botón play debe cambiar de forma al pausar).
3. **Clic medio** en Discord/Spotify sigue enfocando/lanzando la app directo, sin abrir el popout.
4. **Esquina Cloud (arriba a la derecha):** debería mostrar el ícono de nube + chips GCP/AWS con punto verde o rojo según corresponda a tus sesiones reales. Clic en cualquiera despliega la tarjeta completa — confirmá cuenta/proyecto real, el selector de perfil (desplegable), y que "Terminal" abra un `foot` con el perfil correcto exportado (`echo $CLOUDSDK_ACTIVE_CONFIG_NAME` / `echo $AWS_PROFILE`).
5. Si tenés una sesión de AWS expirada, confirmá que aparece el botón "Renovar" y que dispara `aws sso login --use-device-code` en una terminal nueva.
6. Si llega una notificación real de Google Chat, avisame si el filtro la detectó — es lo único de esta ronda que no pude verificar con datos reales (ver §19).

### Rollback

`sudo nixos-rebuild switch --rollback`, o `git revert 592e1ab 7da32a6` (en ese orden, Fase 8 depende de nada de Fase 7 así que el orden no es estrictamente necesario, pero evita conflictos de revert).

## 22. Fix — esquina Cloud: ancho al contenido + rediseño de tarjeta

Feedback de Jerimy sobre la Fase 8 ya switcheada: ancho fijo (360px) no coincidía con el contenido real (~150px cerrada), y la tarjeta necesitaba Válida/Inválida en vez de Activa/Expirada, IDs reales, selector que aplique a terminales nuevas, aviso de perfil temporal, y Consola web/Copiar ID en vez de Terminal.

**Ancho:** `cardWidth` pasa a ser `head.implicitWidth + 24` cerrada (antes 360 fijo), animado a 400px al abrir (`Behavior on width`, igual mecanismo que la altura). Verificado con `WAYLAND_DEBUG=1` capturando la transición completa: `151→201→243→307→331→...→400`, con el `mask` recalculándose en cada frame al tamaño real — nunca más grande que el contenido.

**Selector aplicado a terminales nuevas:** `activate()` en `CloudGcp`/`CloudAws` escribe `~/.cache/quickshell/cloud-context.sh` (`CLOUDSDK_ACTIVE_CONFIG_NAME`/`AWS_PROFILE`, cada uno preservando la línea del otro proveedor). `home.nix` hace que `zsh` lo source en cada terminal nueva + agrega `aws`/`gcloud` a `POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS` **sin tocar `~/.p10k.zsh`** (ese archivo es un dotfile generado por el wizard de p10k, fuera del flake — tocarlo habría sido una edición imperativa fuera de Nix).

**Tarjeta:** estado Válida/Inválida/Desconocida; `Account ID`/`Project ID` reales; aviso amarillo + etiqueta si el perfil AWS activo es `temp-terraform-bootstrap`; botones "Consola web" (`console.cloud.google.com/home/dashboard?project=<projectId>` para GCP, `https://<accountId>.signin.aws.amazon.com/console` para AWS) + "Copiar ID" (`wl-copy`, feedback "Copiado" 1.5s) + "Renovar" solo si inválida (`gcloud auth login` / `aws configure --profile <nombre>`). Botón Terminal retirado.

**Limitación honesta sobre "Consola web" de AWS:** con llaves de acceso estáticas (IAM user, no SSO) no existe una forma real de auto-loguear la sesión web — el link de `*.signin.aws.amazon.com/console` solo pre-llena el Account ID, igual pide usuario/contraseña de IAM a mano. No hay forma de evitar esto sin migrar a AWS SSO/Identity Center.

**Hallazgo real durante la verificación, no asumido:** `~/.aws/config` y `~/.aws/credentials` en este chequeo solo tienen `[default]`/`[profile visible]` — los 3 perfiles nombrados (`jeri-dev`, `devops-lab`, `temp-terraform-bootstrap`) que mencionás todavía no aparecen en ninguno de los dos archivos. El código los va a mostrar apenas existan (lee los archivos reales, no hay nada hardcodeado) — probablemente falta terminar de guardarlos. GCP: la config "personal" sí aparece activa, pero su Project ID vino vacío — confirmá si esa config tiene un project seteado (`gcloud config configurations describe personal`).

Verificado con `qs -p` + datos reales (cuenta GCP "personal", Account ID AWS real `900049843076`, perfil "default"). `nixos-rebuild build` limpio. Commit `bb68bb8`.

### Cómo verificar

1. `nix-rebuild-fast`.
2. Esquina Cloud cerrada: debería verse angosta, ajustada a cloud+GCP+AWS, no un espacio vacío grande.
3. Click para abrir: crece suavemente a ~400px, confirmá que las 2 tarjetas muestran Account ID/Project ID reales y el estado correcto.
4. Si falta configurar los perfiles AWS nombrados o el project de GCP, hacelo y confirmá que aparecen solos (sin reiniciar `qs`, el `Timer` de 5 min los refresca, o abrí/cerrá el popout para forzar un refresh inmediato).
5. Elegí un perfil/config distinto desde el selector, abrí una terminal nueva (`SUPER+Enter` o lo que uses) y confirmá con `echo $AWS_PROFILE`/`echo $CLOUDSDK_ACTIVE_CONFIG_NAME` que quedó seteado, y que el prompt (p10k) muestra el segmento correspondiente.
6. "Copiar ID" → pegá en cualquier lado y confirmá que copió el ID correcto.
7. "Consola web" → confirmá que abre Firefox a la cuenta/proyecto correcto (AWS va a pedir login manual igual, ver limitación de arriba).

### Rollback

`sudo nixos-rebuild switch --rollback`, o `git revert bb68bb8`.

## 23. Estado de ratificación

Fases 0.5 a 8 completas + fix de ancho/rediseño de la esquina Cloud, verificadas con `nixos-rebuild build` + `qs -p` en vivo (datos reales donde fue posible). Pendiente de tu confirmación post-switch. Quedan pendientes, fuera del alcance ya cubierto: `HdmiMenu.qml` sin restylear (diferido a pedido de Jerimy, ver §18), menú nativo del tray al clic derecho (Fase 7, pendiente de investigar `Quickshell.Services.SystemTray`), verificación del filtro de Google Chat con una notificación real, y los 3 perfiles AWS nombrados / el project de GCP (§22).
