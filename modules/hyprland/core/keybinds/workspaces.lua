return function(keys)
  local bind = keys.section("Workspaces")

  for i = 1, 10 do
    local workspace = tostring(i)
    local key = tostring(i % 10)
    bind("SUPER + " .. key, "Ir a un workspace", hl.dsp.focus({ workspace = workspace }), { shown = "SUPER + 1…0" })
    bind("SUPER + SHIFT + " .. key, "Llevar la ventana", hl.dsp.window.move({ workspace = workspace }), { shown = "SUPER + SHIFT + 1…0" })
  end

  bind("SUPER + Tab", "Siguiente", hl.dsp.focus({ workspace = "m+1" }))
  bind("SUPER + SHIFT + Tab", "Anterior", hl.dsp.focus({ workspace = "m-1" }))
  bind("SUPER + BackSpace", "Volver al último", hl.dsp.focus({ workspace = "previous" }))
  bind("SUPER + CTRL + down", "Primero vacío", hl.dsp.focus({ workspace = "empty" }))
  bind("SUPER + mouse_down", "Recorrer con la rueda", hl.dsp.focus({ workspace = "e+1" }), { shown = "SUPER + rueda" })
  bind("SUPER + mouse_up", nil, hl.dsp.focus({ workspace = "e-1" }))
  bind("SUPER + O", "Pasar el workspace a la otra pantalla", hl.dsp.workspace.move({ monitor = "+1" }))
  bind("SUPER + SHIFT + O", "Pasar la ventana a la otra pantalla", hl.dsp.window.move({ monitor = "+1" }))
  bind("SUPER + S", "Zona oculta", hl.dsp.workspace.toggle_special("magic"))
  bind("SUPER + SHIFT + S", "Guardar en la zona oculta", hl.dsp.window.move({ workspace = "special:magic" }))
end
