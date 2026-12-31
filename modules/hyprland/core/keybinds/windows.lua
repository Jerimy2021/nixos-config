return function(keys)
  local bind = keys.section("Ventanas")

  bind("SUPER + Q", "Cerrar", hl.dsp.window.close())
  bind("SUPER + SHIFT + Q", "Forzar cierre", hl.dsp.window.kill())
  bind("SUPER + F", "Pantalla completa", hl.dsp.window.fullscreen())
  bind("SUPER + M", "Maximizar sin tapar la barra", hl.dsp.window.fullscreen({ mode = "maximized" }))
  bind("SUPER + T", "Flotante", hl.dsp.window.float({ action = "toggle" }))
  bind("SUPER + SHIFT + T", "Todas flotantes", function()
    local windows = hl.get_workspace_windows(hl.get_active_workspace())
    local tiled = false
    for _, w in ipairs(windows) do
      tiled = tiled or not w.floating
    end
    for _, w in ipairs(windows) do
      hl.dispatch(hl.dsp.window.float({ action = tiled and "enable" or "disable", window = w }))
    end
  end)
  bind("SUPER + P", "Fijar encima en todos los workspaces", function()
    local window = hl.get_active_window()
    if not window then
      return
    end
    if not window.floating then
      hl.dispatch(hl.dsp.window.float({ action = "enable" }))
    end
    hl.dispatch(hl.dsp.window.pin({ action = "toggle" }))
  end)
  bind("SUPER + J", "Cambiar la división", hl.dsp.layout("togglesplit"))
  bind("SUPER + K", "Intercambiar la división", hl.dsp.layout("swapsplit"))
  bind("ALT + Tab", "Siguiente ventana", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
  end)

  local step = {
    left = { -30, 0 },
    right = { 30, 0 },
    up = { 0, -30 },
    down = { 0, 30 },
  }

  for direction in pairs(step) do
    bind("SUPER + " .. direction, "Mover el foco", hl.dsp.focus({ direction = direction }), { shown = "SUPER + flechas" })
  end
  for direction in pairs(step) do
    bind("SUPER + SHIFT + " .. direction, "Mover la ventana", hl.dsp.window.swap({ direction = direction }), { shown = "SUPER + SHIFT + flechas" })
  end
  for direction, by in pairs(step) do
    bind(
      "SUPER + SHIFT + ALT + " .. direction,
      "Cambiar el tamaño",
      hl.dsp.window.resize({ x = by[1], y = by[2], relative = true }),
      { shown = "SUPER + SHIFT + ALT + flechas", repeating = true }
    )
  end

  bind("SUPER + mouse:272", "Arrastrar la ventana", hl.dsp.window.drag(), { mouse = true, shown = "SUPER + clic izquierdo" })
  bind("SUPER + mouse:273", "Cambiar el tamaño con el ratón", hl.dsp.window.resize(), { mouse = true, shown = "SUPER + clic derecho" })
end
