# NixOS Architecture
## Hito 011 — Huella, teclas de la ThinkPad y atajos ordenados

## 1. Lector de huella (solo `thinkpad-p51`)

El lector de la P51 es un Validity `138a:0097`. `libfprint` no lo soporta, así que no sirve
`services.fprintd.enable`. Se usan tres piezas:

| Pieza | De dónde sale | Qué hace |
|---|---|---|
| `python-validity` 0.15 | `modules/fingerprint/python-validity.nix` | Habla con el lector |
| `open-fprintd` | nixpkgs | Ofrece el servicio D-Bus `net.reactivated.Fprint` |
| `fprintd-*` y `pam_fprintd` | nixpkgs | Registran y comprueban la huella |

- El firmware sale del controlador de Lenovo, con su hash fijado, y se extrae al construir.
- `fprintd` no va entero en `systemPackages`: su archivo D-Bus chocaría con el de `open-fprintd`.
- `python-validity` usa `Restart=always` porque el lector se reinicia al prepararse. No hay regla
  udev: con ella, detener el servicio lo volvía a arrancar.
- Al volver de la suspensión se reinicia el controlador.

### Seguridad

- `open-fprintd` deja que cualquier usuario llame a `RegisterDevice`. Un programa sin permisos
  podría hacerse pasar por el lector y aprobar `sudo`. `open-fprintd.conf` reserva a root esa
  llamada, `EnrollStart`, `RunCmd`, `Suspend` y `Resume`. Por eso registrar un dedo pide `sudo`.
- En D-Bus, una regla con `send_member` exige `send_interface`. Sin ella el bus no arranca.

### Dónde se usa

| Lugar | Huella | Motivo |
|---|---|---|
| Inicio de sesión | No | La contraseña abre el llavero; con huella quedaría cerrado |
| Pantalla de bloqueo | Sí, a la vez que la contraseña | Dos `PamContext` en paralelo |
| `sudo` | Sí, 10 s o 2 intentos; luego contraseña | |
| Ventana de permisos (polkit) | No | |

En el bloqueo, cinco huellas malas obligan a usar la contraseña. Un salto del reloj de más de 6 s
indica que el equipo estuvo suspendido y vuelve a escuchar el lector.

## 2. Teclas especiales

Los nombres salen de `thinkpad_acpi` y de `xkeyboard-config`.

- F8 y F10 no ejecutan nada: el núcleo ya cambia la radio (`RFKILL_INPUT`). El atajo solo avisa
  del estado. Si también la cambiara, se anularían.
- Fn+4 suspende a través de `logind`, sin atajo.
- `code:642` es la tecla de recortes. Va por código porque su nombre no existe en todas las
  versiones de `libxkbcommon`.

## 3. Atajos

- `core/keybinds.lua` carga un archivo por tema desde `core/keybinds/`.
- Cada atajo lleva su descripción. La lista de `SUPER+CTRL+K` sale de `hyprctl binds -j`, así que
  no puede quedar desactualizada. `assets/atajos.txt` se elimina.
- `shown` cambia el texto que se muestra. Los atajos con la misma descripción salen una vez, y los
  que no llevan nombre no salen.
- `SUPER+M` hacía lo mismo que `SUPER+F`: `fullscreen(1)` ignora el número. Ahora usa
  `mode = "maximized"`.
- `SUPER+SHIFT+Q` usa `window.kill` en lugar de buscar el proceso con `grep`.

## 4. Indicador en pantalla

`Osd.qml` escucha el evento `custom` de Hyprland (`hl.dsp.event("osd …")`). No lanza `quickshell
ipc` en cada pulsación, porque al mantener una tecla se repite 50 veces por segundo.

## 5. Verificación

- La configuración completa de `thinkpad-p51` y de `laptop` evalúa con el `flake.lock` del repo.
- Con un lector simulado, y `open-fprintd` y `pam_fprintd` reales: registro, permisos, dedo
  correcto, dedo incorrecto, límite de cinco, reinicio del controlador y vuelta de suspensión.
- El cifrado de `python-validity` funciona con Python 3.14 y `cryptography` 49.
- Los atajos se ejecutaron con un `hl` simulado: sin choques, sin funciones ni teclas inexistentes.
- Falta comprobar en el equipo: compilación del controlador, lector real y nombre de cada tecla.
