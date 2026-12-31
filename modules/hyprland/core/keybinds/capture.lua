return function(keys)
  local bind = keys.section("Capturas")
  local run = keys.run

  bind("PRINT", "Copiar una zona", run([[grim -g "$(slurp)" - | wl-copy]]))
  bind("SHIFT + PRINT", "Guardar y copiar una zona", run("grimblast --notify copysave area"), { shown = "SHIFT + IMPR PANT · SUPER + ALT + S" })
  bind("SUPER + ALT + S", nil, run("grimblast --notify copysave area"))
  bind("CTRL + PRINT", "Guardar y copiar la ventana", run("grimblast --notify copysave active"))
  bind("SUPER + PRINT", "Guardar y copiar la pantalla", run("grimblast --notify copysave screen"), { shown = "SUPER + IMPR PANT · SUPER + ALT + F" })
  bind("SUPER + ALT + F", nil, run("grimblast --notify copysave screen"))
end
