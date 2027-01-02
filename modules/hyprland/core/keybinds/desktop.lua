local function zoom(step)
  return function()
    local current = hl.get_config("cursor.zoom_factor") or 1
    hl.config({ cursor = { zoom_factor = math.max(1, math.min(10, current + step)) } })
  end
end

return function(keys)
  local bind = keys.section("Escritorio")
  local run, panel = keys.run, keys.panel

  bind("SUPER + CTRL + K", "Ver todos los atajos", panel("toggleLauncher atajos"))
  bind("SUPER + A", "Tablero", panel("toggleAgenda"))
  bind("SUPER + N", "Notificaciones", panel("toggleNotifCenter"))
  bind("SUPER + SHIFT + N", "No molestar", panel("toggleDnd"))
  bind("SUPER + SHIFT + W", "Wi-Fi y SSH", panel("toggleNetworkMenu"))
  bind("SUPER + SHIFT + A", "Elegir dónde suena", panel("toggleAudioMenu"))
  bind("SUPER + SHIFT + B", "Bluetooth", panel("toggleBluetoothMenu"))
  bind("SUPER + SHIFT + H", "Luz nocturna", panel("toggleNightLight"))
  bind("SUPER + Y", "No suspender", panel("toggleCaffeine"))
  bind("SUPER + CTRL + W", "Elegir fondo", panel("toggleLauncher wallpaper"))
  bind("SUPER + ALT + W", "Fondo al azar", panel("randomWallpaper"))
  bind("SUPER + ALT + G", "Modo juego", run("hypr-gamemode"))

  bind("SUPER + L", "Bloquear", run("atmosfera-bloqueo"), { shown = "SUPER + L · SUPER + CTRL + L" })
  bind("SUPER + CTRL + L", nil, run("atmosfera-bloqueo"))
  bind("SUPER + CTRL + Q", "Menú de apagado", panel("togglePowerMenu"))
  bind("SUPER + CTRL + SHIFT + ALT + Q", "Cerrar la sesión", hl.dsp.exit())
  bind("SUPER + CTRL + B", "Reiniciar la barra", run([[bash -c 'pkill quickshell; sleep 0.3; qs']]))
  bind("SUPER + SHIFT + R", "Recargar Hyprland", run("hyprctl reload"))

  bind("SUPER + SHIFT + mouse_down", "Zoom", zoom(0.5), { shown = "SUPER + SHIFT + rueda" })
  bind("SUPER + SHIFT + mouse_up", nil, zoom(-0.5))
  bind("SUPER + SHIFT + Z", "Quitar el zoom", function()
    hl.config({ cursor = { zoom_factor = 1 } })
  end)
end
