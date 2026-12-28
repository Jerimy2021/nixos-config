{ pkgs, panelMode }:

pkgs.writeShellScriptBin "hdmi-control" ''
  HYPRCTL=${pkgs.hyprland}/bin/hyprctl
  WPCTL=${pkgs.wireplumber}/bin/wpctl
  PWDUMP=${pkgs.pipewire}/bin/pw-dump
  JQ=${pkgs.jq}/bin/jq
  MODE="''${1:-status}"

  HDMI_NAME=""
  for f in /sys/class/drm/card*-HDMI-A-*/status; do
    [ -f "$f" ] || continue
    if [ "$(cat "$f")" = "connected" ]; then
      HDMI_NAME=$(basename "$(dirname "$f")" | sed 's/^card[0-9]*-//')
      break
    fi
  done

  hl_monitor() {
    # $1=output $2=mode $3=position $4=scale $5=disabled ("true"/"false",
    # opcional, default "false") $6=mirror (nombre de output a espejar,
    # opcional, default "none")
    #
    # Hito 004 follow-up 21 — dos bugs reales encontrados en vivo con el
    # TV conectado, ninguno de los dos era la sintaxis heredada del
    # keyword clásico `monitor=`:
    #
    # 1) mode="disable"/position="" (lo que se asumía en el follow-up 20
    #    sin poder probarlo) NO sirve. Confirmado con `hyprctl eval`
    #    directo: tira "error applying field 'mode'" y "... 'position'",
    #    y el monitor se queda encendido pese al "ok" cosmético de
    #    llamadas previas. La forma real de apagar/prender un output es
    #    el campo booleano `disabled` — confirmado en vivo:
    #    `hl.monitor({output="HDMI-A-1", disabled=true})` sí lo saca de
    #    `hyprctl monitors -j` (solo sigue apareciendo en `monitors all
    #    -j`), y re-encenderlo requiere pasar `disabled=false` explícito
    #    junto con mode/position válidos — pasar solo mode/position sin
    #    el campo disabled NO lo reactiva (probado en vivo).
    #
    # 2) position="mirror,eDP-1" (sintaxis clásica del keyword
    #    `monitor=`) tampoco sirve acá — mismo error, "error applying
    #    field 'position'". El espejo es un campo SEPARADO, `mirror`,
    #    que toma el nombre del output a espejar (o "none" para
    #    desactivar el espejo) — confirmado en vivo: con
    #    `mirror="eDP-1"` `hyprctl monitors all -j` muestra
    #    `"mirrorOf":"0"` (el id interno de eDP-1) en vez de sus propias
    #    coordenadas/tamaño, y `mirror="none"` lo devuelve a extend
    #    normal sin tocar nada más.
    disabled="''${5:-false}"
    mirror="''${6:-none}"
    "$HYPRCTL" eval "hl.monitor({output=\"$1\", mode=\"$2\", position=\"$3\", scale=$4, disabled=$disabled, mirror=\"$mirror\"})"
  }

  set_default_sink_matching() {
    # Busca un sink cuyo nombre/descripción contenga $1 (case-insensitive)
    # dentro de la sección "Sinks:" de `wpctl status` y lo hace default.
    # No falla si no encuentra nada — el audio simplemente se queda en el
    # sink que ya estaba activo.
    #
    # Reintentos: encontrado en vivo con el TV real (reproducido dos
    # veces en la misma sesión) que, encadenando un cambio de modo justo
    # después de otro (p.ej. laptop-only -> extend con menos de ~1s de
    # diferencia), el sink nuevo que switch_audio_profile() debería
    # haber creado a veces todavía no aparece en el PRIMER `wpctl
    # status` posterior al `wpctl set-profile` — aun cuando la consulta
    # de disponibilidad de perfil en pw-dump ya decía "yes". Un segundo
    # intento inmediato (llamado a mano) sí lo encontraba. Mismo patrón
    # de reintento corto que switch_audio_profile(), por la misma razón:
    # más robusto que asumir "no hay match" cuando en realidad es
    # "todavía no asentó".
    id=""
    for _ in 1 2 3 4; do
      id=$("$WPCTL" status 2>/dev/null | awk -v pat="$1" '
        /Sinks:/{f=1; next}
        /Sources:/{f=0}
        f && tolower($0) ~ tolower(pat) {
          for (i=1;i<=NF;i++) if ($i ~ /^[0-9]+\.$/) { print substr($i,1,length($i)-1); exit }
        }
      ')
      [ -n "$id" ] && break
      sleep 0.3
    done
    [ -n "$id" ] && "$WPCTL" set-default "$id"
  }

  find_audio_profile() {
    # $1=nombre de perfil preferido (duplex, con input) $2=fallback (solo output)
    # Busca en TODOS los Audio/Device de pw-dump (no asume que es la
    # tarjeta 47 — otro hardware podría enumerar distinto) el primero
    # cuyo EnumProfile tenga $1 o $2 con available="yes", prefiriendo $1.
    # Devuelve "<device_id> <profile_index>" o nada si no encontró nada.
    "$PWDUMP" 2>/dev/null | "$JQ" -r --arg pref "$1" --arg fallback "$2" '
      [ .[] | select(.info.props["media.class"]? == "Audio/Device")
        | . as $d
        | ($d.info.params.EnumProfile // [])[]
        | select(.available == "yes")
        | select(.name == $pref or .name == $fallback)
        | {device: $d.id, index: .index, name: .name}
      ]
      | sort_by(.name != $pref)
      | .[0]
      | if . then "\(.device) \(.index)" else empty end
    '
  }

  switch_audio_profile() {
    # $1 = "hdmi" | "laptop" — cambia el PERFIL de la tarjeta ALSA antes
    # de que exista ningún sink que buscar (ver comentario largo arriba,
    # follow-up 21). No falla si no encuentra un perfil que matchee — el
    # audio simplemente se queda como estaba, igual que
    # set_default_sink_matching.
    if [ "$1" = "hdmi" ]; then
      pref="output:hdmi-stereo+input:analog-stereo"; fallback="output:hdmi-stereo"
    else
      pref="output:analog-stereo+input:analog-stereo"; fallback="output:analog-stereo"
    fi
    # Reintentos — causa raíz real encontrada en vivo (reproducida 3/3
    # veces, medida con precisión): la disponibilidad del perfil de
    # audio HDMI en PipeWire/ALSA (api.acp) sigue al ESTADO DEL LINK DE
    # VIDEO HDMI, no es independiente. Confirmado midiendo con `date`:
    # tras re-habilitar el output de video HDMI-A-1 con `hl.monitor()`,
    # `pw-dump` siguió reportando "output:hdmi-stereo+..." como
    # available="no" durante ~1.5s consistentes (1.52s/1.49s/1.52s en
    # tres corridas) antes de pasar a "yes" — el audio digital viaja
    # sobre el mismo cable/enlace que el video (ELD vía DRM/KMS), así
    # que el jack-detect de audio tiene que esperar a que el link de
    # video termine de re-negociarse. Esto es DISTINTO de (y más lento
    # que) la sospecha original de "la tarjeta ALSA se reabre al cambiar
    # de perfil" — importa sobre todo en `extend`/`mirror`/`hdmi-only`
    # cuando el output de video HDMI-A-1 venía de estar apagado (p.ej.
    # viniendo de `laptop-only`). Presupuesto de reintento
    # dimensionado con margen real sobre la medición de arriba, no a
    # ojo: 12 intentos x 0.3s = 3.6s tope (solo se paga completo si de
    # verdad no hay perfil disponible — sale del loop apenas encuentra
    # uno, así que el caso común con el link ya estable no se retrasa).
    result=""
    for _ in $(seq 1 12); do
      result=$(find_audio_profile "$pref" "$fallback")
      [ -n "$result" ] && break
      sleep 0.3
    done
    [ -z "$result" ] && return 0
    "$WPCTL" set-profile ''${result% *} ''${result#* }
    # Da tiempo a que WirePlumber cree/promueva el sink nuevo tras el
    # cambio de perfil antes de que set_default_sink_matching intente
    # encontrarlo — confirmado en vivo que sin esta espera corta el
    # primer `wpctl status` inmediatamente después puede no listar
    # todavía el sink nuevo.
    sleep 0.5
  }

  case "$MODE" in
    status)
      if [ -n "$HDMI_NAME" ]; then
        echo "{\"connected\":true,\"name\":\"$HDMI_NAME\"}"
      else
        echo "{\"connected\":false,\"name\":null}"
      fi
      ;;
    extend)
      [ -z "$HDMI_NAME" ] && exit 0
      hl_monitor "eDP-1" "${panelMode}" "0x0" 1
      hl_monitor "$HDMI_NAME" "preferred" "auto" 1
      switch_audio_profile "hdmi"
      set_default_sink_matching "hdmi"
      ;;
    mirror)
      [ -z "$HDMI_NAME" ] && exit 0
      hl_monitor "eDP-1" "${panelMode}" "0x0" 1
      # $6="eDP-1" -> campo `mirror`, no position="mirror,eDP-1" (ver
      # comentario en hl_monitor arriba, esa sintaxis clásica también
      # falla acá).
      hl_monitor "$HDMI_NAME" "preferred" "0x0" 1 false "eDP-1"
      switch_audio_profile "hdmi"
      set_default_sink_matching "hdmi"
      ;;
    hdmi-only)
      [ -z "$HDMI_NAME" ] && exit 0
      hl_monitor "$HDMI_NAME" "preferred" "0x0" 1
      # eDP-1 apagado: hl.monitor NO acepta mode="disable"/position=""
      # (ver comentario en hl_monitor arriba) — hay que pasar un
      # mode/position válidos igual (los últimos conocidos-buenos) junto
      # con disabled=true, que es el campo que realmente apaga el output.
      hl_monitor "eDP-1" "${panelMode}" "0x0" 1 true
      switch_audio_profile "hdmi"
      set_default_sink_matching "hdmi"
      ;;
    laptop-only)
      # ORDEN IMPORTA — bug real encontrado en vivo: si se apaga HDMI
      # ANTES de prender eDP-1, y eDP-1 ya venía apagado (p.ej. viniendo
      # de hdmi-only), hay una ventana donde CERO monitores están
      # habilitados a la vez. Confirmado en vivo que Hyprland entra en
      # un estado del que `hl.monitor({disabled=false})` YA NO puede
      # sacarlo por sí solo después — hyprctl seguía devolviendo "ok"
      # pero el monitor se quedaba "disabled":true para siempre, ambos
      # outputs a la vez, pantalla del laptop literalmente apagada.
      # Recuperado en esa prueba solo con `hyprctl reload` (fuerza
      # releer monitors.lua desde cero). Fix: SIEMPRE prender el output
      # que va a quedar activo ANTES de apagar el que se va — mismo
      # orden que ya usaba hdmi-only (por eso ese caso nunca mostró el
      # bug al probarlo). Nunca debe haber un instante con cero
      # monitores habilitados.
      hl_monitor "eDP-1" "${panelMode}" "0x0" 1
      [ -n "$HDMI_NAME" ] && hl_monitor "$HDMI_NAME" "preferred" "auto" 1 true
      switch_audio_profile "laptop"
      set_default_sink_matching "built-in"
      ;;
    *)
      echo "Uso: hdmi-control [status|extend|mirror|hdmi-only|laptop-only]" >&2
      exit 1
      ;;
  esac
''
