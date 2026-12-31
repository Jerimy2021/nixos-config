return function(keys)
  local bind = keys.section("Pestañas")

  bind("SUPER + G", "Agrupar o desagrupar", hl.dsp.group.toggle())
  bind("SUPER + ALT + right", "Cambiar de pestaña", hl.dsp.group.next(), { shown = "SUPER + ALT + ←/→" })
  bind("SUPER + ALT + left", nil, hl.dsp.group.prev())
  bind("SUPER + ALT + down", "Sacar la ventana del grupo", hl.dsp.window.move({ out_of_group = true }))
  for i = 1, 9 do
    bind("SUPER + ALT + " .. i, "Ir a una pestaña", hl.dsp.group.active({ index = i }), { shown = "SUPER + ALT + 1…9" })
  end
end
