return function(keys)
  local bind = keys.section("Música")
  local run = keys.run
  local locked = { locked = true }

  bind("SUPER + space", "Reproducir o pausar", run("playerctl play-pause"))
  bind("SUPER + period", "Siguiente canción", run("playerctl next"))
  bind("SUPER + comma", "Canción anterior", run("playerctl previous"))
  bind("XF86AudioPlay", nil, run("playerctl play-pause"), locked)
  bind("XF86AudioPause", nil, run("playerctl play-pause"), locked)
  bind("XF86AudioNext", nil, run("playerctl next"), locked)
  bind("XF86AudioPrev", nil, run("playerctl previous"), locked)
end
