# NixOS Architecture
## Hito 012 — Panel de proyecto en F12

## 1. Qué cambia

`proyecto` reemplaza a `sidepad-toggle`. El panel anterior tapaba el código, usaba una sola carpeta
para todo y Claude no sabía qué archivo estaba abierto.

| Orden | Atajo | Qué hace |
|---|---|---|
| `proyecto` | F12, `SUPER+CTRL+←/→` | Muestra u oculta el proyecto |
| `proyecto elegir` | `SUPER+F12`, `SUPER+CTRL+↑` | Cambia de proyecto |
| `proyecto abrir CARPETA` | «Proyecto aquí» en nixfm | Abre esa carpeta |

- Cada proyecto vive en su workspace especial, `special:proyecto-<nombre>-<suma>`, y sigue abierto al
  ocultarlo.
- Sin proyecto a la vista, F12 abre el repositorio de la terminal activa. Si no lo hay, el último
  proyecto; y si tampoco, pregunta.
- Si se cerró una de las tres ventanas, F12 abre solo esa.

## 2. Ventanas

- Son ventanas en mosaico, no flotantes, para mover el borde entre ellas. `preselect` fija el lado y
  `splitratio` el tamaño, así que la posición del cursor no influye.
- Cada paso espera a que la ventana anterior exista. Un `flock` ignora F12 mientras se abren.
- Hyprland marca lo que lanza un atajo con `HL_INITIAL_WORKSPACE_TOKEN` y lleva su primera ventana al
  workspace donde se pulsó. Neovim salía ahí y la zona del proyecto quedaba vacía, con el teclado
  tomado. El script borra la marca y, si una ventana aparece en otro sitio, la mueve.
- Si una ventana no abre, se cierra la zona vacía y llega un aviso. Los pasos quedan en
  `$XDG_RUNTIME_DIR/proyecto.log`.
- `special_scale_factor` pasa a 1.0 para usar toda la pantalla. También afecta a `SUPER+S`.

## 3. Conexión con Neovim

- `claudecode.nvim` (repo `nvim-config`) abre un servidor local y anota su puerto en
  `~/.claude/ide/<puerto>.lock`. `proyecto-claude` busca el del Neovim de su propio panel, subiendo por
  los procesos padre, y pasa el puerto a Claude. Con `claude --ide` fallaría si hay dos Neovim abiertos.
- `claude --continue` no recoge las conversaciones de Avante: omite las del Agent SDK. Si aún no hay
  conversación, termina con error y se abre una nueva.
- La sesión de archivos se guarda al perder el foco, porque cerrar la ventana no da tiempo a Neovim.
  No se guarda con una comparación abierta: al restaurarla quedaría rota.

## 4. Avisos

Los `hooks` van en un archivo aparte, con `--settings`, para no tocar `~/.claude/settings.json`. No
avisan si el proyecto está a la vista. El botón «Abrir» del aviso lleva al proyecto.

## 5. Verificación

- `proyecto` se probó con ventanas `foot` y Neovim reales sobre sway, con un `hyprctl` traducido:
  abrir, ocultar, reabrir una ventana y tocar el aviso.
- Claude Code 2.1.358 se conectó a Neovim 0.12.4 con `nvim-config`, y `:w` aceptó un cambio.
- La configuración completa de `thinkpad-p51` evalúa.
- Falta comprobar en el equipo: reparto de las ventanas en Hyprland y avisos con una sesión real.
