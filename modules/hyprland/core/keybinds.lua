local dir = os.getenv("HOME") .. "/.config/hypr/core/keybinds/"
local keys = dofile(dir .. "lib.lua")

for _, name in ipairs({
  "apps",
  "windows",
  "groups",
  "workspaces",
  "desktop",
  "capture",
  "media",
  "thinkpad",
}) do
  dofile(dir .. name .. ".lua")(keys)
end
