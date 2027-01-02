{ pkgs, panelMode }:

pkgs.writeShellScriptBin "hdmi-control" ''
  HYPRCTL=${pkgs.hyprland}/bin/hyprctl
  WPCTL=${pkgs.wireplumber}/bin/wpctl
  PWDUMP=${pkgs.pipewire}/bin/pw-dump
  JQ=${pkgs.jq}/bin/jq
  MODE="''${1:-status}"
  EXTERNAL_MODE="''${EXTERNAL_DISPLAY_MODE:-preferred}"

  HDMI_NAME=""
  for f in /sys/class/drm/card*-*/status; do
    case "$f" in
      *-HDMI-A-*/status | *-DP-*/status) ;;
      *) continue ;;
    esac
    if [ "$(cat "$f")" = "connected" ]; then
      HDMI_NAME=$(basename "$(dirname "$f")" | sed 's/^card[0-9]*-//')
      break
    fi
  done

  hl_monitor() {
    disabled="''${5:-false}"
    mirror="''${6:-none}"
    "$HYPRCTL" eval "hl.monitor({output=\"$1\", mode=\"$2\", position=\"$3\", scale=$4, disabled=$disabled, mirror=\"$mirror\"})"
  }

  set_default_sink_matching() {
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
    "$PWDUMP" 2>/dev/null | "$JQ" -r --arg pref "$1" --arg fallback "$2" '
      [ .[] | select(.info.props["media.class"]? == "Audio/Device")
        | . as $d
        | ($d.info.params.EnumProfile // [])[]
        | select(.available == "yes")
        | select(.name == $pref or (.name | startswith($fallback)))
        | {device: $d.id, index: .index, name: .name}
      ]
      | sort_by(.name != $pref)
      | .[0]
      | if . then "\(.device) \(.index)" else empty end
    '
  }

  switch_audio_profile() {
    if [ "$1" = "hdmi" ]; then
      pref="output:hdmi-stereo+input:analog-stereo"; fallback="output:hdmi-stereo"
    else
      pref="output:analog-stereo+input:analog-stereo"; fallback="output:analog-stereo"
    fi
    result=""
    for _ in $(seq 1 12); do
      result=$(find_audio_profile "$pref" "$fallback")
      [ -n "$result" ] && break
      sleep 0.3
    done
    [ -z "$result" ] && return 0
    "$WPCTL" set-profile ''${result% *} ''${result#* }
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
      hl_monitor "$HDMI_NAME" "$EXTERNAL_MODE" "auto" 1
      switch_audio_profile "hdmi"
      set_default_sink_matching "hdmi"
      ;;
    mirror)
      [ -z "$HDMI_NAME" ] && exit 0
      hl_monitor "eDP-1" "${panelMode}" "0x0" 1
      hl_monitor "$HDMI_NAME" "$EXTERNAL_MODE" "0x0" 1 false "eDP-1"
      switch_audio_profile "hdmi"
      set_default_sink_matching "hdmi"
      ;;
    hdmi-only)
      [ -z "$HDMI_NAME" ] && exit 0
      hl_monitor "$HDMI_NAME" "$EXTERNAL_MODE" "0x0" 1
      hl_monitor "eDP-1" "${panelMode}" "0x0" 1 true
      switch_audio_profile "hdmi"
      set_default_sink_matching "hdmi"
      ;;
    laptop-only)
      hl_monitor "eDP-1" "${panelMode}" "0x0" 1
      [ -n "$HDMI_NAME" ] && hl_monitor "$HDMI_NAME" "$EXTERNAL_MODE" "auto" 1 true
      switch_audio_profile "laptop"
      set_default_sink_matching "built-in"
      ;;
    *)
      echo "Uso: hdmi-control [status|extend|mirror|hdmi-only|laptop-only]" >&2
      exit 1
      ;;
  esac
''
