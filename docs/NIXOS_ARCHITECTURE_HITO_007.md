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

### workspace-wallpaper
- El binario es `awww`: nixpkgs renombró `swww`, paquete y ejecutable.
- `--prefer saturation` es obligatorio: sin él matugen aborta con "Multiple source
  colors found" en imágenes con varios colores dominantes.
- No hay señal de refresco: QuickShell lee los cambios de forma reactiva.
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
  Lo sustituye el agente propio de QuickShell (§8).
- **hyprlock:** `source` apuntaba a `theme/` y `colors.conf` estaba vacío, por lo que los
  acentos no tenían color. Los colores del tema viven en
  `modules/hyprland/themes/cyberdream/colors.conf`. Se quitaron `disable_loading_bar` y
  `grace`, que ya no existen en hyprlock 0.9.
- **Retirados:** `prismlauncher` y la plantilla de matugen para kitty. `[templates]` queda
  vacío porque matugen exige la sección.
- **Resolución de la ThinkPad:** `NIXOS_HOST` solo se definía en Home Manager, que no
  llega a la sesión gráfica. `hyprland.lua` caía en su valor por defecto (`laptop`) y
  usaba 1366x768. Ahora se define en `modules/nixos/desktop.nix` con
  `environment.sessionVariables`, que PAM carga al iniciar sesión.

## 8. SSH, permisos y llavero

Regla de selección: lo visual tiene que ser personalizable y usar `Theme` y `ShellConfig`;
lo que no se ve puede ser un servicio estándar.

- **SSH bajo demanda:** `sshd` está configurado pero no arranca solo. Se enciende desde el
  popout de Wi-Fi (`SshToggle.qml`), que llama a `ssh-control`. Una regla de polkit permite
  iniciar y detener únicamente `sshd.service`, sin contraseña, desde la sesión local.
  `remoteAccess.startOnBoot = true` en un host lo deja siempre encendido. Apagarlo impide
  conexiones nuevas, pero no corta las abiertas.
- **Ventana de contraseña:** `modules/quickshell/modules/polkit/PolkitDialog.qml` es el
  agente de polkit y sustituye a `hyprpolkitagent`. Solo puede haber uno por sesión: si
  QuickShell no está en marcha, no hay ventana.
- **Opciones** en `modules/home/desktop/quickshell.nix`: `modules.ssh`, `modules.polkit`,
  `polkit.width` y `polkit.dim`.
- **gnome-keyring** se desbloquea con la contraseña de inicio de sesión.
  PAM lo arranca con `--login` y se cierra a los 2 minutos si nadie ejecuta `--start`. GNOME
  lo hace por autostart, que Hyprland no procesa; aquí lo hace `keyring-start`.
- **Claude Desktop y el llavero:** no reconoce Hyprland como escritorio y su cifrado queda
  desactivado aunque el llavero esté abierto. El overlay fija
  `--password-store=gnome-libsecret` en el lanzador.
  `gcr-ssh-agent` se desactiva porque ya se usa el `ssh-agent` de Home Manager.
- **fwupd** actualiza el firmware con `fwupdmgr`.
- **Retirados:** `set-wallpaper` y `pywal` (los reemplaza `workspace-wallpaper` con
  matugen) y `papirus-folders`, que no puede modificar iconos del store. nixfm ya dibuja
  sus carpetas con la paleta del wallpaper.

## 9. Bloqueo y reposo

- `hypridle.conf` usa `hl.dsp.dpms({ action = ... })`: el Hyprland en Lua rechaza
  `dispatch dpms off`, así que la pantalla no se apagaba por inactividad.
- `security.pam.services.hyprlock` da a hyprlock su propia configuración de PAM. Antes
  recurría a la de `su`.
- `HandlePowerKey = "ignore"`: logind apagaba el equipo con una pulsación corta antes de
  que Hyprland abriera el menú de energía, que ya estaba asignado a `XF86PowerOff`.

## 10. Retiro del Dashboard

El Hito 006 §8.1 dejó el Dashboard sin disparador visual, a la espera de un panel nuevo
(agenda, clima y 3 toggles) que saldrá de la pestaña superior central. Se retira antes de
construir ese panel.

- **Reubicado:** Acceso SSH en el popout de Wi-Fi, No molestar en el centro de
  notificaciones y el selector de fondos en `modules/wallpaper/`.
- **Retirado sin reemplazo por ahora:** calendario, medidores de rendimiento, mezclador de
  volumen, vista de workspaces, accesos a carpetas y cabecera de perfil. Siguen en el
  historial de git. `services/SystemStats.qml` se conserva.
- **Atajos:** `SUPER+SHIFT+W` abre Wi-Fi y SSH; `SUPER+SHIFT+B` abre Bluetooth.
