# NixOS Architecture
## Hito 009 — Arranque, acceso y bloqueo

## 1. Qué cambia

| Pantalla | Antes | Ahora |
|---|---|---|
| Menú de versiones | systemd-boot, 5 s | Igual: se conserva para volver a una versión anterior |
| Carga del sistema | Líneas `[ OK ]` | Plymouth con el tema `copo`; `Esc` muestra las líneas |
| Inicio de sesión | LightDM por defecto | greetd con QuickShell (`modules/greeter`) |
| Bloqueo | hyprlock | El mismo diseño, con hyprlock de respaldo |

El diseño «Atmósfera» se hizo en Claude Design: lluvia, nieve o estrellas sobre el fondo.

## 2. Fondos

- **Origen:** cualquier imagen de `~/Pictures/Wallpapers`. La carpeta personal es privada y
  el usuario `greeter` no puede leerla. El servicio `atmosfera-fondos` guarda copias de
  1920x1080 en `/var/lib/atmosfera/fondos`, legibles por cualquier usuario del equipo.
- **Cuándo:** en cada arranque y al cambiar la carpeta. Si llegan imágenes durante el
  proceso, vuelve a revisarla antes de terminar.
- **Catálogo:** `catalogo.json` guarda el acento (matugen) y si la zona del reloj es clara,
  que decide el color del texto y de las partículas.
- **Rotación:** cada pantalla de acceso avanza una imagen y un clima. El bloqueo mantiene la
  imagen de la sesión y cambia el clima.
- **Escritorio:** el primer workspace usa el mismo fondo del acceso. `WorkspaceSync` lee el
  catálogo en vez de una lista fija de 9 rutas. Se retiró `waypaper --random` del autostart,
  porque cambiaba el fondo después.
- **Agua:** `water` en `modules/nixos/greeter.nix` indica desde qué altura hay ondas.
- **Foto:** `~/.face.icon`; sin ella se muestra la inicial.

## 3. Decisiones

- **Hyprland en vez de sway** como base del acceso: ya funciona en los gráficos del equipo.
- **Acceso de emergencia:** si la pantalla termina sin iniciar sesión, se abre `agreety`,
  un acceso de texto.
- **Bloqueo caído:** `allow_session_lock_restore` permite que hyprlock tome el relevo.
  Mientras tanto Hyprland mantiene la sesión bloqueada.
- **`inhibit_sleep = 3`** en hypridle: espera al bloqueo antes de suspender.
- **`i915` en el initrd:** la animación aparece desde el principio. Ambos hosts usan Intel.
- **Llavero:** `greetd` lo abre por PAM con la contraseña de acceso.

## 4. Instalación

La primera vez se instala con `nixos-rebuild boot` y un reinicio. Con `switch`, cambiar el
gestor de acceso cierra la sesión abierta.

## 5. Verificación

Probado en una máquina virtual con la configuración de `thinkpad-p51` sin NVIDIA: animación,
rotación, contraseña incorrecta y correcta, llavero, bloqueo, bloqueo caído y acceso de
emergencia. En el equipo real falta comprobar gráficos, suspensión, batería y apagado.

Los iconos son Material Symbols Rounded, de Google (Apache 2.0).
