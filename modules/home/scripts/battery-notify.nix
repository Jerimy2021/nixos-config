{ pkgs, ... }:

pkgs.writeShellScriptBin "battery-notify" ''
  NOTIFY=${pkgs.libnotify}/bin/notify-send
  BAT=$(${pkgs.coreutils}/bin/ls -d /sys/class/power_supply/BAT* 2>/dev/null | ${pkgs.coreutils}/bin/head -n 1)
  if [ -z "$BAT" ]; then
    exit 0
  fi

  notified_20=false
  notified_15=false

  while true; do
    capacity=$(${pkgs.coreutils}/bin/cat "$BAT/capacity")
    status=$(${pkgs.coreutils}/bin/cat "$BAT/status")

    if [ "$status" = "Discharging" ]; then
      if [ "$capacity" -le 15 ] && [ "$notified_15" = false ]; then
        "$NOTIFY" -u critical "Batería baja" "Restante: ''${capacity}%"
        notified_15=true
      elif [ "$capacity" -le 20 ] && [ "$capacity" -gt 15 ] && [ "$notified_20" = false ]; then
        "$NOTIFY" -u normal "Batería baja" "Restante: ''${capacity}%"
        notified_20=true
      elif [ "$capacity" -gt 20 ]; then
        notified_20=false
        notified_15=false
      fi
    else
      notified_20=false
      notified_15=false
    fi

    ${pkgs.coreutils}/bin/sleep 60
  done
''
