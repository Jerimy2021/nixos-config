# NixOS Architecture
## Hito 010 — Escritorio despejado y con movimiento

## 1. Qué cambia

| Pieza | Antes | Ahora |
|---|---|---|
| Isla central | Siempre visible, con el nombre de la app; tapaba las pestañas | Solo sin ventanas, o al acercar el cursor al borde de arriba; muestra fecha y próximo evento |
| GCP y AWS | Esquina superior derecha; tapaba minimizar y cerrar | Nube en la barra, con los mismos botones |
| Campana | Borde derecho; tapaba la barra de desplazamiento | En la barra, con contador de no leídas |
| Avisos | Uno a la vez; el nuevo borraba al anterior | Hasta cuatro; los urgentes van primero y esperan a «Entendido» |
| Panel | Agrupado por app | Urgentes, Mensajes y Sistema |
| Agenda | Panel propio | Tablero: calendario, agenda, música y temperatura |
| Cambio de workspace | Una transición distinta por workspace | Círculo que se abre desde el punto de la barra |

El diseño se hizo en Claude Design y toma ideas de `caelestia-dots/shell`, sin copiar código.

## 2. Notificaciones

- **Urgentes:** las de urgencia crítica. Encienden el marco y se muestran sobre pantalla completa.
- **Sistema:** las apps de `systemApps` en `NotifServer.qml`. No interrumpen, salvo si son
  temporales, traen botones o vienen de la agenda.
- **Mensajes:** el resto. Una app desconocida interrumpe, para no perder avisos.

## 3. Color y movimiento

- `Theme.accentTarget` recibe el color y `Theme.activeAccent` lo sigue en 0,9 s. Los archivos y
  los bordes de Hyprland usan `accentTarget`, para no ejecutar un proceso por cada fotograma.
- Los paneles cambian de tamaño desde el borde con `Theme.springCurve`.
- La línea del marco vive en la capa inferior, para que no cruce los paneles.
- Cada workspace nuevo elige un fondo sin usar mientras queden.
- `SystemStats` solo consulta con el tablero abierto: `nvidia-smi` despierta la gráfica.

## 4. Hyprland en Lua

- `bezier` y `animation` dentro de `hl.config` se ignoraban en silencio. Ahora se usan
  `hl.curve` y `hl.animation`.
- `hyprctl keyword` no funciona con Lua. El zoom y el modo juego usan `hl.config`.
- El volumen con cuatro dedos usa `hl.gesture`, y el volumen no pasa de 100 %.
- Las capas de QuickShell llevan `no_anim`, porque ya se animan solas.

## 5. Pestañas de los grupos

- La franja de Hyprland medía 14 px, sin fondo, y el amarillo era su color por defecto.
- Cada pestaña es ahora un botón de 32 px. La activa usa el acento del fondo y las demás son
  oscuras. `WorkspaceSync` cambia el color junto con los bordes.
- El botón se dibuja con `indicator_height` y no con `gradients`: así no queda una línea debajo.
  Por eso `height` vale 1 y `text_offset` baja el título hasta el centro.
- Clic cambia de pestaña, la rueda pasa a la siguiente y el botón central cierra. Con teclado:
  `SUPER+ALT+←/→` o `SUPER+ALT+1..9`.
- `zsh` pone de título la carpeta, o el programa en marcha y su carpeta. Solo usa el nombre del
  programa: los argumentos pueden llevar claves y se verían en la pestaña.

## 6. Verificación

QuickShell 0.3.2 sobre sway sin pantalla, con Hyprland, nube, agenda y música simulados: clics,
avisos, tablero, cambio de workspace y tamaños 1920, 1366 y 1100. Los archivos Lua se ejecutaron
con una versión simulada de `hl`, comprobando curvas y nombres contra Hyprland 0.55.4.
En el equipo real falta comprobar desenfoque, animaciones de ventanas, gestos y modo juego.
