hl.config({ animations = { enabled = true } })

local curves = {
  md3_decel = { { 0.05, 0.7 }, { 0.1, 1 } },
  md3_accel = { { 0.3, 0 }, { 0.8, 0.15 } },
  menu_decel = { { 0.1, 1 }, { 0, 1 } },
  spring = { { 0.3, 1.25 }, { 0.4, 1 } },
}

for name, points in pairs(curves) do
  hl.curve(name, { type = "bezier", points = points })
end

local animations = {
  { leaf = "windowsIn", speed = 5, bezier = "spring", style = "popin 80%" },
  { leaf = "windowsOut", speed = 2.5, bezier = "md3_accel", style = "popin 85%" },
  { leaf = "windowsMove", speed = 4.5, bezier = "spring" },
  { leaf = "border", speed = 6, bezier = "md3_decel" },
  { leaf = "fade", speed = 3, bezier = "md3_decel" },
  { leaf = "layersIn", speed = 3, bezier = "menu_decel", style = "slide" },
  { leaf = "layersOut", speed = 1.6, bezier = "md3_accel" },
  { leaf = "fadeLayersIn", speed = 2, bezier = "menu_decel" },
  { leaf = "fadeLayersOut", speed = 2, bezier = "md3_accel" },
  { leaf = "workspaces", speed = 5.5, bezier = "menu_decel", style = "slidevert" },
  { leaf = "specialWorkspace", speed = 3.5, bezier = "md3_decel", style = "slidevert" },
}

for _, animation in ipairs(animations) do
  animation.enabled = true
  hl.animation(animation)
end
