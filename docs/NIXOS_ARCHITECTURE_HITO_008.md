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
- [ ] Fase 2: centro de notificaciones (07)
- [ ] Fase 3: launcher (06)
- [ ] Fase 4: agenda del día (05A)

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
