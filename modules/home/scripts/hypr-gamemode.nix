{ pkgs, ... }:

pkgs.writeShellScriptBin "hypr-gamemode" ''
  if [ "$(hyprctl getoption animations:enabled -j | ${pkgs.jq}/bin/jq -r 'if .bool == true or .int == 1 then "si" else "no" end')" = si ]; then
    hyprctl eval 'hl.config({
      animations = { enabled = false },
      decoration = { rounding = 0, blur = { enabled = false }, shadow = { enabled = false } },
      general = { gaps_in = 0, gaps_out = 0, border_size = 1 }
    })'
    notify-send "🎮 Modo Juego: ACTIVADO" "Rendimiento máximo."
    exit
  fi

  hyprctl reload
  notify-send "💻 Modo Juego: DESACTIVADO" "Entorno restaurado."
''
