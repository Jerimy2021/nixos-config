# NixOS + Hyprland — Mapa de Arquitectura del Sistema
## Hito 007 — Hosts modulares y código sin comentarios

**Fecha:** 2026-12-27
**Rama:** `feature/thinkpad-p51-host`

## 1. Motivo

`hosts/laptop` y `hosts/thinkpad-p51` eran dos copias casi idénticas:
`scripts.nix` (625 líneas) se diferenciaba en 4 y `filemanager.nix` en ninguna.
Cada cambio había que hacerlo dos veces.

## 2. Estructura

```
hosts/<host>/
  configuration.nix           hostname, NVIDIA y stateVersion
  home.nix                    extras y display.panelMode
  hardware-configuration.nix  generado
modules/nixos/                sistema común a todos los hosts
modules/home/
  packages/                   listas de paquetes por tema
  shell/                      zsh y prompt (starship)
  programs/                   foot, git, neovim, rofi, direnv, ssh
  desktop/                    gtk, kde, hyprland, quickshell, asociaciones de archivos
  scripts/                    un archivo por script
```

El resto de `modules/` (quickshell, hyprland, rofi, matugen...) sigue siendo
configuración cruda que `modules/home` enlaza.

### Reglas

- Un ajuste común va en `modules/`; en `hosts/` solo entra lo que cambia por equipo.
- Lo que no usan todos los hosts no se importa en `default.nix`: lo importa el host
  (`programs/ssh.nix`).
- El nombre del host sale de `networking.hostName` mediante `osConfig`.
- Los overlays van en `modules/nixos/overlays.nix`: con `useGlobalPkgs = true`,
  Home Manager usa el `pkgs` del sistema.
- Formato: `nix fmt`.
- Un host nuevo es una carpeta en `hosts/` más su nombre en la lista de `flake.nix`.

## 3. Cambios de comportamiento

- Laptop: gana el alias `la`, y `fastfetch` corre antes de `exec bash` en una TTY
  (antes estaba después y no se ejecutaba nunca).
- Ambos: `direnv` (y Starship en la ThinkPad) se inicia después del bloque propio de zsh.

## 4. Claude

- `claude-code` sale de `nixpkgs-claude`, separado del `nixpkgs` del sistema, para
  actualizarlo sin mover lo demás.
- `claude-desktop` usa el `.deb` oficial de Anthropic. Del flake `poeck` solo se toma
  la receta; versión y hash se fijan en `modules/claude-desktop/source.json` y se
  actualizan con `update.sh`. Se añade `pipewire`, que la receta no incluía.

## 5. Decisiones que estaban en comentarios de los scripts

El texto original completo se conserva en el commit `dd6d5d5`.

### set-wallpaper
- El binario es `awww`: nixpkgs renombró `swww`, paquete y ejecutable.
- `--prefer saturation` es obligatorio: sin él matugen aborta con "Multiple source
  colors found" en imágenes con varios colores dominantes.
- No hay señal de refresco: QuickShell lee los cambios de forma reactiva.

### workspace-wallpaper
- La paleta de nixfm va en `filemanager-palette.json`, separada de `palette.json`,
  para no arriesgar el tema de la barra.
- `--json hex` devuelve los modos claro y oscuro juntos: una sola ejecución de matugen
  alimenta ambas cachés.
- Los colores se toman en pares de Material (`background`/`on_background`,
  `primary_container`/`on_primary_container`) porque garantizan contraste legible.

### sidepad-toggle
- Sin argumentos (atajo de teclado) abre el selector de rofi. Con `$1` (nixfm, "Open in
  sidepad") usa esa carpeta directamente.

### system-stats
- La temperatura de CPU se lee de `/sys` buscando `coretemp` por nombre: el índice
  `hwmonN` cambia entre reinicios. Evita depender de `lm_sensors`.
- `nvidia-smi` puede fallar con la GPU en offload y dormida. Es normal: se devuelve
  `null` y no se despierta la GPU para leerla.

### hdmi-control
- Un monitor se apaga con `disabled=true`, junto a `mode` y `position` válidos.
  `mode="disable"` no funciona, y para encenderlo hay que pasar `disabled=false`.
- El espejo es el campo `mirror`, no `position="mirror,eDP-1"`.
- **El orden importa:** siempre se enciende la pantalla que queda antes de apagar la otra.
  Con cero monitores activos Hyprland no se recupera sin `hyprctl reload`.
- El perfil de audio HDMI tarda alrededor de 1,5 s en aparecer tras activar el video. De
  ahí los 12 intentos de 0,3 s, la espera de 0,5 s y los 4 intentos al buscar el sink.
- El dispositivo de audio se busca en todos los de `pw-dump`: su número varía por equipo.

### nixfm-fileops
- `trash` implementa la especificación de freedesktop.org: ni `ktrash6` ni `kioclient`
  servían.
- Entre discos distintos sale con código 2 en vez de borrar definitivamente.
- La ruta se codifica con `@uri` de jq para no añadir otra dependencia.

## 6. Prompt "Islas"

Diseño B de Claude Design, en `modules/home/shell/starship.nix`, igual en todos los
hosts. Sustituye al powerline anterior de la ThinkPad y a Powerlevel10k en la laptop,
que además dependía de un `~/.p10k.zsh` sin gestionar.

- `prompt-palette <wallpaper>` genera `~/.cache/prompt/starship.toml` con la paleta del
  wallpaper. Lo llama `workspace-wallpaper` en segundo plano. La paleta se calcula una
  vez por imagen y queda en `~/.cache/prompt/palettes.json`.
- No se usa una plantilla de matugen, como proponía el diseño, porque
  `workspace-wallpaper` ejecuta matugen con `--dry-run` y las plantillas no se escriben.
- Con cambios rápidos de workspace gana el último wallpaper pedido.
- Mientras no haya paleta se usan los colores fijos de `palettes.base`.
- Los glifos se escriben por código para que no se pierdan al copiar.
- Usuario y host solo aparecen por SSH o como root. La hora se quitó porque ya está en
  la barra.

## 7. Fallos corregidos

- **Sesión de systemd:** Hyprland no activaba `graphical-session.target`, así que
  `battery-notify` estaba instalado pero nunca corría. `autostart.lua` arranca ahora
  `hyprland-session.target`, que lo activa. Se hace en la misma orden que
  `import-environment` porque los servicios necesitan `WAYLAND_DISPLAY`, y con `stop`
  previo para que se reinicien al volver a entrar.
- **Agente de polkit:** se llamaba a `/usr/lib/polkit-gnome/...`, que no existe en NixOS.
  Lo sustituye el servicio `hyprpolkitagent`.
- **hyprlock:** `source` apuntaba a `theme/` y `colors.conf` estaba vacío, por lo que los
  acentos no tenían color. Los colores del tema viven en
  `modules/hyprland/themes/cyberdream/colors.conf`. Se quitaron `disable_loading_bar` y
  `grace`, que ya no existen en hyprlock 0.9.
- **Retirados:** `prismlauncher` y la plantilla de matugen para kitty. `[templates]` queda
  vacío porque matugen exige la sección.
