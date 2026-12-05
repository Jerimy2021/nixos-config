-- ==============================================================================
-- THINKPAD P51: MONITORES
-- Panel interno Full HD
-- ==============================================================================

hl.monitor({
  output = "eDP-1",
  mode = "1920x1080@60",
  position = "0x0",
  scale = 1
})

-- Pantallas externas: HDMI / Mini DisplayPort
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = 1
})
