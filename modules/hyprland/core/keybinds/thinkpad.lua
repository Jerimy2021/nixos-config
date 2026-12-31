return function(keys)
  local bind = keys.section("Teclas ThinkPad")
  local run, panel, notice = keys.run, keys.panel, keys.notice

  local function key(name)
    return { locked = true, shown = name }
  end

  local function held(name)
    return { locked = true, repeating = true, shown = name }
  end

  bind("XF86AudioMute", "Silenciar", notice("volume", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), key("F1"))
  bind("XF86AudioLowerVolume", "Bajar el volumen", notice("volume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held("F2"))
  bind("XF86AudioRaiseVolume", "Subir el volumen", notice("volume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held("F3"))
  bind("XF86AudioMicMute", "Apagar el micrófono", notice("mic", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), key("F4"))
  bind("XF86MonBrightnessDown", "Bajar el brillo", notice("brightness", "brightnessctl s 10%-"), held("F5"))
  bind("XF86MonBrightnessUp", "Subir el brillo", notice("brightness", "brightnessctl s 10%+"), held("F6"))
  bind("XF86Display", "Pantallas externas", panel("toggleHdmiMenu"), { shown = "F7" })
  bind("XF86WLAN", "Encender o apagar el Wi-Fi", notice("wlan"), key("F8"))
  bind("XF86Tools", "Tablero", panel("toggleAgenda"), { shown = "F9" })
  bind("XF86Bluetooth", "Encender o apagar el Bluetooth", notice("bluetooth"), key("F10"))
  bind("XF86Keyboard", "Ver todos los atajos", panel("toggleLauncher atajos"), { shown = "F11" })
  bind("XF86Favorites", "Proyecto: Neovim, terminal y Claude", run("proyecto"), { shown = "F12 (estrella)" })
  bind("SUPER + XF86Favorites", "Cambiar de proyecto", run("proyecto elegir"), { shown = "SUPER + F12" })
  bind("code:642", "Copiar una zona", run([[grim -g "$(slurp)" - | wl-copy]]), { shown = "Fn + IMPR PANT" })

  bind("XF86Calculator", "Calculadora", panel("toggleLauncher calc"), { shown = "Tecla calculadora" })
  bind("XF86ScreenSaver", "Bloquear", run("atmosfera-bloqueo"), key("Tecla candado"))
  bind("XF86HomePage", "Navegador", run("firefox"), { shown = "Tecla navegador" })
  bind("XF86WWW", nil, run("firefox"))
  bind("XF86Explorer", "Archivos", run("nixfm"), { shown = "Tecla carpeta" })
  bind("XF86MyComputer", nil, run("nixfm"))
  bind("XF86PowerOff", "Menú de apagado", panel("togglePowerMenu"), key("Botón de encendido"))
end
