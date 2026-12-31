-- ==============================================================================
-- REGLAS DE VENTANAS Y CAPAS (Sintaxis Lua - Estilo Jakoolit / End4)
-- ==============================================================================

hl.window_rule({ match = { class = "^proyecto-.*$" }, opacity = "0.95 override 0.90 override 1.0 override" })
hl.window_rule({ match = { class = "^(foot)$" }, opacity = "0.80 override 0.70 override 1.0 override" })
-- Hito 005 §6 (migración final: dolphin -> nixfm). Clase real verificada
-- en vivo (lanzado en la sesión real, `hyprctl clients -j` contra la
-- ventana resultante) antes de asumir nada — mismo criterio que ya
-- exigía este comentario para Dolphin. nixfm no llama
-- QGuiApplication::setDesktopFileName() en main.cpp, así que Qt cae a
-- su heurística de app_id por default (dominio de organización
-- invertido — setOrganizationDomain("nixos.local") en main.cpp da
-- "local.nixos.", confirmado con hyprctl, con el punto final incluido)
-- — no cambia aunque exista un .desktop instalado, verificado en vivo
-- lanzando el binario con el .desktop ya construido en el store.
hl.window_rule({
  name = "nixfm-float",
  match = { class = "^(local.nixos.)$" },
  float = true,
  size = "60% 70%",
  center = true,
  opacity = "0.80 override 0.65 override"
})
hl.window_rule({ match = { class = "^(nemo)$" }, opacity = "0.90 override 0.80 override" })
hl.window_rule({ match = { class = "^(code-oss)$" }, opacity = "0.95 override 0.85 override 1.0 override" })

-- --- 4. MAGIA EN LAS CAPAS (Rofi, QuickShell)
hl.layer_rule({
  name = "rofi-glass",
  match = { namespace = "^(rofi)$" },
  blur = true,
  ignore_alpha = 0,
  animation = "popin 80%",
  xray = true
})
-- QuickShell (Hito 004) usa un solo namespace de layer-shell ("quickshell")
-- para todas sus superficies — barra, dashboard y centro de notificaciones
-- comparten esta regla. Confirmado en vivo con `hyprctl layers -j`, no
-- asumido (era "waybar" antes de la migración).
hl.layer_rule({
  match = { namespace = "^(quickshell)$" },
  no_anim = true,
  blur = true,
  ignore_alpha = 0.1,
  xray = true
})
