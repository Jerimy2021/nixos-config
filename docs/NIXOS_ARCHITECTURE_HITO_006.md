# NixOS + Hyprland — Mapa de Arquitectura del Sistema
## Jerimy's Laptop | Hito 006 — Shell estilo caelestia (marco + barra lateral + popouts + Cloud)

**Fecha del checkpoint:** 2026-11-29
**Estado:** **Checkpoint de planificación — cero QML/Lua tocado todavía.** Este documento es el plan por fases pedido antes de escribir código. Rama creada: `hito-06-shell-frame` (sin commits de implementación aún).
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

1. ~~Checkpoint del Hito 006~~ — **este documento.** Parar acá y esperar tu revisión.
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

1. **Esquinas cóncavas sin plugin nativo** (§4) — spike de 1 sola esquina con `QtQuick.Shapes` antes de construir el resto.
2. **Gaps asimétricos de Hyprland** (§3.1) — confirmar sintaxis real de `gaps_out` por lado en este fork Lua (0.55+) y si hay doble-conteo con el `exclusiveZone` de la barra, mismo tipo de gotcha que `margins.top` en Hito 004 §18.2.
3. **Fuentes Rubik / Material Symbols Rounded** — confirmado vía `nix search`: `pkgs.rubik` (2.200, "Rubik Font - 5 weight Roman + Italic family") y `pkgs.material-symbols` (4.0.0-unstable) existen directo en nixpkgs, sin fetchurl ni `google-fonts` completo. Van a `fonts.packages` en `configuration.nix` junto a `nerd-fonts.jetbrains-mono`/`font-awesome` ya existentes.
4. **`Quickshell.Services.Mpris`** — nunca importado en ningún archivo existente del repo; confirmar que el `quickshell` de nixpkgs instalado lo trae antes de comprometer `popouts/Media.qml` a esa API (mismo tipo de verificación que ya se hizo para `Quickshell.Networking`, que una nota vieja del repo decía erróneamente que no existía — Hito 004 §25.9).
5. **Menú nativo de tray al click derecho** (Discord/GChat/Spotify) — requiere acceso a `StatusNotifierItem`/`org.kde.StatusNotifierItem` por QML; no hay precedente en el repo (hoy Discord/Spotify no están en el tray de sistema vía QuickShell, son launchers de ventana). A investigar en Fase 7 si `Quickshell.Services.SystemTray` (o equivalente) expone esto, o si hace falta mantener un `nm-applet`-style spawneo externo para el menú nativo específicamente.
6. **Perfiles de energía** (popout de batería) — ningún servicio existente expone esto; candidato `powerprofilesctl` (`power-profiles-daemon`, no confirmado si está habilitado en `configuration.nix`) — a verificar en Fase 6.

---

## 8. Preguntas abiertas para Jerimy (bloquean decisiones de diseño, no solo detalles de implementación)

### 8.1 Destino de `Dashboard.qml` (perfil, quick toggles, calendario, volumen, performance gauges, workspaces overview — 5 pestañas con 9 addendums de pulido en Hito 004)

El brief de Hito 006 no lo menciona en ningún lado — ni en la especificación visual, ni en las fases, ni en "qué se mantiene". Opciones:
- (a) Se mantiene intacto, tal cual, y necesita un nuevo trigger (el reloj ya no vive en una píldora con hover-abre-dashboard; en el mockup el reloj no tiene ninguna interacción declarada).
- (b) Se retira del todo (ver si algo de su contenido debería mudarse a un popout, ej. ¿`VolumeMixer` pasa a ser parte del popout de Media o de un entry de volumen nuevo que no está en el mockup?).
- (c) Otra cosa — dímelo.

### 8.2 Destino del popout de HDMI (`HdmiMenu.qml`) y de `WallpaperPickerPopup.qml`

Tampoco mencionados. `HdmiMenu` probablemente se reubica sin cambios de fondo (la cápsula HDMI condicional puede vivir dentro de `StatusIcons.qml` cuando `Hdmi.connected`, igual que hoy) — ¿confirmás eso, o tiene otro destino? `WallpaperPickerPopup` — ¿sigue accesible por el mismo keybind (`SUPER+CTRL+W`), sin entry dedicado en la barra, o querés que la esquina Cloud/algún otro entry lo dispare?

### 8.3 Power — botón simple vs. panel con confirmación

El mockup muestra un botón suelto sin popout ni estado visual de "activo". ¿Se mantiene el mecanismo actual de `PowerMenu.qml` (panel con 5 acciones + hold-to-confirm de 600ms) pero reubicado para nacer de este botón con esquina cóncava (consistente con el resto de popouts), o el mockup representa fielmente la intención final (un click dispara una acción única, ej. siempre abre `hyprlock`, y el resto de acciones viven en otro lado)?

### 8.4 Tray: ¿se pierde el foco-de-ventana de Discord/Spotify?

Hoy clickear a Discord/Spotify en la barra enfoca la ventana si ya corre, o la lanza si no (`app-toggle`). El brief nuevo dice "clic izquierdo abre su popout" — si eso reemplaza el foco-de-ventana, ¿cómo se enfoca la ventana real de Discord/Spotify ahora (un botón dentro del popout, ej. el mismo "Abrir Discord" que ya aparece en el mockup, pero que hoy no existe como acción en ningún script)? ¿Mantenemos `app-toggle` como acción de ese botón?

### 8.5 Perfiles de energía — ¿qué backend?

¿Hay `power-profiles-daemon`/`powerprofilesctl` ya en uso en este sistema (no encontrado en esta investigación), o preferís implementarlo con otra cosa (ej. `tlp`, o simple toggle de gobernador de CPU a mano)?

### 8.6 Esquinas cóncavas — ¿aceptás el spike con `QtQuick.Shapes` (§4) como plan A?

Es una decisión real de alcance/riesgo: es la pieza más nueva técnicamente de todo el hito (nada en el repo hizo algo parecido antes) y el proyecto de referencia real la resuelve con un plugin C++ que ya decidimos no adoptar en rondas anteriores. Si el spike no da un resultado visualmente limpio, la alternativa es simplificar el diseño (esquinas redondeadas convexas normales, sin el efecto "mordido"/soldado al marco) — ¿preferís que pare y te muestre el resultado del spike antes de construir el resto, o que siga con el plan B (`RadialGradient` de `Qt5Compat.GraphicalEffects`) sin pedir permiso si el plan A falla?

---

## 9. Verificación — qué se podrá confirmar con `build` y qué necesita `switch` (anticipado, mismo patrón que Hitos anteriores)

- `nixos-rebuild build --flake .#laptop` valida únicamente el lado Nix (opciones de `home.nix`, que los paquetes nuevos — `google-cloud-sdk`, `awscli2`, fuentes — existen y resuelven). **No valida QML** — igual que en todos los hitos anteriores, la verificación visual real se hace con `qs -p <copia aislada>` contra la sesión Hyprland real, con offsets temporales para no confundir instancia de prueba vs. producción (técnica ya establecida, ver Hito 004 §14.1/§21.4/§23.8).
- Nadie en ninguna sesión de este repo ha tenido `sudo` interactivo — si este patrón se repite, cada fase se verifica con `build`+`qs -p` en vivo, y el `nixos-rebuild switch` real (cambio de `autostart.lua` para que el marco/barra nuevos sean lo que realmente arranca) queda pendiente de que Jerimy lo corra con su contraseña, igual que todo Hito 004/005.
- **Riesgo explícito de la Fase 3** (retirar la barra horizontal actual): si se edita `autostart.lua` antes de que la barra nueva esté funcional, y Hyprland se reinicia antes del próximo `switch`, el usuario se queda sin ningún shell — mismo riesgo ya evitado con ML4W (Hito 003) y ya documentado como lección en Hito 004 §5. Se mantendrá `autostart.lua` apuntando a la versión vieja hasta que la barra nueva esté completa y verificada en vivo (Fases 3-7), y solo se hace el cambio de autostart al final, en un commit propio, fácil de revertir.

---

## 10. Estado de ratificación

Checkpoint de planificación — nada implementado todavía. Este documento se actualizará (no se reescribirá) a medida que cada fase se complete y se verifique, siguiendo el mismo patrón de addendums que `NIXOS_ARCHITECTURE_HITO_004.md`. **Pendiente de tu revisión antes de tocar cualquier `.qml`/`.lua`** — en particular, las 6 preguntas de §8.

**FIN DEL CHECKPOINT — Hito 006, Fase 1**
