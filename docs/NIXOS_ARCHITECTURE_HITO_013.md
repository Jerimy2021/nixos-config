# NixOS Architecture
## Hito 013 — Pantallas externas en la P51 y menú de sonido

## 1. Pantallas externas

`hdmi-control` solo miraba conectores `HDMI-A-*`. En la P51 el puerto HDMI cuelga de la NVIDIA y el
kernel lo llama `DP-3`, `DP-4` o `DP-5`, así que el menú de F7 decía siempre que no había nada
conectado. Ahora cuenta cualquier `HDMI-A-*` o `DP-*` de cualquier tarjeta. El panel interno, `eDP-1`,
queda fuera.

- El perfil de audio acepta cualquier `output:hdmi-stereo*`, porque el sufijo cambia según el puerto.
- Con «Solo TV», al desconectar el cable se vuelve a encender la pantalla de la laptop. El cambio
  tarda hasta 5 segundos, lo que dura el sondeo de `Hdmi.qml`.

## 2. Bloqueo al conectar el HDMI

La Intel dibuja el escritorio y la NVIDIA (driver 580) saca la imagen por el HDMI. Con los valores de
fábrica, la NVIDIA rechazaba cada cuadro con `Device or resource busy`, la TV quedaba en negro y al
cambiar la resolución Hyprland dejaba de responder.

| Variable en `hosts/thinkpad-p51/configuration.nix` | Efecto |
|---|---|
| `AQ_MGPU_NO_EXPLICIT=1` | No pasa a la NVIDIA la señal de espera de la copia |
| `AQ_FORCE_LINEAR_BLIT=0` | No obliga a que la copia entre tarjetas sea lineal |
| `EXTERNAL_DISPLAY_MODE` | Resolución de cualquier pantalla externa |

- Se probaron tres repartos desde una TTY con la TV conectada antes de abrir Hyprland. Ninguno dio el
  error; se eligió este porque se vio en la TV y mantiene la Intel como principal, que gasta menos.
- Aquamarine lee las `AQ_*` al arrancar, así que `hl.env` llega tarde. Van en `sessionVariables`, que
  también alcanza a la pantalla de inicio.
- La TV solo ofrece 4K a 30 Hz. Se usa 1080p a 60 Hz, que es lo probado y se mueve más fluido. Para un
  monitor con más resolución hay que cambiar `EXTERNAL_DISPLAY_MODE`.

### Destellos magenta

Con `AQ_MGPU_NO_EXPLICIT=1` nadie espera a que la NVIDIA termine de copiar el cuadro. Aquamarine borra
el cuadro en magenta antes de dibujarlo, y la TV lo mostraba a medio hacer.
`hosts/thinkpad-p51/aquamarine-wait-for-copy.patch` agrega un `glFinish` al final de la copia, solo
cuando esa variable está activa.

- Hyprland se compila en la laptop, porque ya no coincide con el paquete del caché.
- Al subir de versión, si el parche deja de aplicar, hay que revisar si aquamarine ya espera la copia.

## 3. Menú de sonido

| Cómo se abre | Qué hace |
|---|---|
| `SUPER+SHIFT+A` | Abre o cierra el menú |
| Altavoz de la barra | Clic abre el menú, clic derecho silencia |
| «Elegir dónde suena» en F7 | Abre el mismo menú |

- Muestra las salidas y los micrófonos de PipeWire. Elegir uno cambia
  `Pipewire.preferredDefaultAudioSink` o `preferredDefaultAudioSource`, y WirePlumber lo recuerda.
- El volumen del menú es el de la salida elegida.
