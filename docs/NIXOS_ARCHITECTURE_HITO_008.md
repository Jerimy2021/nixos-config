# NixOS + Hyprland — Mapa de Arquitectura del Sistema
## Hito 008 — Agenda, launcher y notificaciones

**Fecha:** 2026-12-28
**Rama:** `feature/thinkpad-p51-host`

## 1. Alcance

Sale del mockup de alta fidelidad de Claude Design, tableros 04 a 07. El 03 y los
anteriores ya están construidos y superados por el shell actual.

| Tablero | Decisión |
|---|---|
| 04 · Dashboard | Descartado: repite controles que ya están en la barra |
| 05A · Agenda del día | Elegido: agenda, clima y 3 toggles, desde la pestaña superior |
| 05B · Semana | Descartado: demasiado grande para un vistazo |
| 05C · Planificador | Su "agregar rápido" puede sumarse después a la 05A |
| 06 · Launcher | Elegido: sustituye a rofi desde el borde inferior |
| 07 · Notificaciones | Elegido: agrupadas por app, en el borde derecho |

## 2. Fases

- [x] Fase 1: correcciones previas (energía, Bluetooth, icono de SSH, atajos)
- [x] Fase 2: centro de notificaciones (07)
- [x] Fase 3: launcher (06)
- [x] Fase 4: agenda del día (05A)

## 3. Fase 1 — Correcciones

- **Menú de energía:** pasa a `modules/bar/popouts/PowerMenu.qml` y sale del botón de la
  barra con `PopoutFrame`, como pedía el Hito 006 §8.3. Mantiene la confirmación de 600 ms
  y muestra el nombre de la acción al pasar el cursor.
- **Bluetooth apagado al arrancar:** `powerOnBoot = false`. El applet de blueman también lo
  encendía al detectar el adaptador, por su plugin `PowerManager`. Se desactiva junto con
  `KillSwitch`, que depende de él y lo volvería a cargar. El applet se queda porque es el
  agente de emparejamiento.
- **Icono de SSH:** aparece en `StatusIcons` solo con `sshd` activo y abre el popout de
  Wi-Fi. `Ssh.qml` consulta cada 30 s, o cada 5 s con el popout abierto.
- **Órdenes de Hyprland:** `hyprctl dispatch` evalúa Lua, así que `exit`, `togglegroup` y
  `workspaceopt allfloat` fallaban. Cerrar sesión, `SUPER+G`, `SUPER+SHIFT+T` y la salida
  directa usan ahora `hl.dsp.*`.

## 4. Fase 2 — Centro de notificaciones

- **Piezas** en `modules/quickshell/modules/notifications/`: `NotificationCenter` (panel),
  `NotificationGroup` y `NotificationItem` (contenido), `NotificationPopups` (aviso
  entrante), `NotificationHandle` (pestaña del borde derecho), `DndToggle` (duraciones) y
  `EdgePanel` (superficie soldada al borde derecho con `ConcaveCorner`).
- **Agrupación:** `NotifServer.appLabel` decide el grupo. Google Chat llega desde el
  navegador y se reconoce por el contenido, con el mismo criterio que su popout. Los
  iconos y colores por app están en `NotifServer.appStyle`.
- **Avisos cerrados por su app:** desaparecen del historial. Antes quedaban referencias a
  objetos ya destruidos.
- **Aviso entrante:** se muestra el último, durante `toastTimeout`, y se detiene con el
  cursor encima. Los críticos se quedan hasta ocultarlos. No aparecen con No molestar ni
  con el panel abierto.
- **Imágenes en el texto:** se eliminan las etiquetas `<img>` para que un aviso no pueda
  cargar contenido remoto.
- **Opciones** en `modules/home/desktop/quickshell.nix`: `notifications.width`,
  `toastWidth`, `toastTimeout` y `handle`.
- **Diferencias con el mockup:** No molestar conserva las duraciones que ya existían, y el
  margen inferior es mayor para que su curva no toque la del marco.
- **Atajos:** `SUPER+ALT+←/→` cambia de pestaña dentro de un grupo de ventanas.

## 5. Fase 3 — Launcher

- **Piezas:** `services/Launcher.qml` (modos, búsqueda y acciones) y
  `modules/quickshell/modules/launcher/` (`LauncherPanel`, `LauncherList`,
  `LauncherWallpapers`, `LauncherEmojis`, `LauncherCalc`).
- **Modos:** sin prefijo busca apps; `>wallpaper`, `>proyecto`, `>clip`, `>ventanas`,
  `>atajos`, `>emoji` y `>enlaces`; `=` calcula. Cada uno se abre también por IPC con
  `quickshell ipc call uiState toggleLauncher <modo>`.
- **Orden de las apps:** coincidencia del nombre y número de usos, guardado en el estado
  de QuickShell (`launcher.json`).
- **Calculadora:** `qalc`. Se traducen la coma decimal, «% de» y «a» en conversiones
  (`5 km a m`). Al aceptar una coma decimal, los argumentos de función van con `;`.
- **Emojis:** `emojis.nix` genera `emojis.json` al compilar, con los nombres en español de
  Unicode CLDR. Se omiten las variantes de tono de piel. Al elegir uno se escribe con
  `wtype`; si falla, se copia.
- **Fondos:** reemplaza a `WallpaperPicker`. El acento del launcher anticipa el color del
  fondo seleccionado. `SUPER+ALT+W` usa `randomWallpaper` en vez de `waypaper --random`,
  que cambiaba la imagen sin actualizar la paleta.
- **Rofi** sigue instalado como respaldo en `SUPER+SHIFT+D`, y `sidepad-toggle` aún lo
  usa. Se retira cuando el launcher esté confirmado en uso real.
- **Opciones** en `modules/home/desktop/quickshell.nix`: `launcher.width` y
  `launcher.rows`.

## 6. Fase 4 — Agenda del día

- **Piezas:** `services/Agenda.qml`, `Weather.qml`, `NightLight.qml` y `Caffeine.qml`;
  `modules/quickshell/modules/agenda/`; y `agenda-control` en `modules/home/scripts/`.
  Se abre con un clic en la pestaña superior o con `SUPER+A`.
- **Google Calendar:** se lee la dirección secreta en formato iCal. Es de solo lectura y no
  necesita un proyecto de Google Cloud ni un token. `agenda-control add` la guarda en
  `~/.config/agenda/calendars` con permisos 600; nunca va al repositorio. Admite varias.
- **Sin conexión:** se usa la última copia, en `~/.cache/agenda`, y el panel lo indica.
- **Eventos omitidos:** los cancelados y los rechazados por la cuenta dueña del calendario.
- **Enlaces de reunión:** solo se reconocen direcciones `https` de Meet, Zoom y Teams, para
  que una invitación ajena no pueda abrir otra página desde «Unirse».
- **Posponer:** la agenda no modifica el calendario. Mueve 10 minutos el recordatorio local.
- **Clima:** Open-Meteo, sin clave. La ciudad se detecta con GeoJS a partir de la IP
  pública al iniciar, cada 30 minutos y al abrir la agenda. Un clic en el clima permite
  escribir otra ciudad, que queda fija; dejarlo vacío vuelve al modo automático. La última
  ciudad se guarda en el estado de QuickShell (`weather.json`). `weather.place` y sus
  coordenadas son el respaldo si nunca se pudo detectar. Con `weather.auto = false` no se
  consulta GeoJS, y con `weather.place = ""` no hay clima.
- **Luz nocturna:** antes había dos mecanismos, `wlsunset` por horario y `hyprshade` en
  `SUPER+SHIFT+H`, que podían sumarse. `NightLight` maneja ambos usos con `wlsunset`. El
  cambio manual dura hasta el siguiente cambio de horario. Se pierde la transición gradual.
- **Cafeína:** bloqueo `idle` de `systemd-inhibit`, que `hypridle` respeta. No impide
  suspender a mano ni al cerrar la tapa.
- **Opciones** en `modules/home/desktop/quickshell.nix`: `agenda`, `weather` y `nightLight`.
